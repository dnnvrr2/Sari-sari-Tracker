// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $StoreProfilesTable extends StoreProfiles
    with TableInfo<$StoreProfilesTable, StoreProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoreProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeNameMeta = const VerificationMeta(
    'storeName',
  );
  @override
  late final GeneratedColumn<String> storeName = GeneratedColumn<String>(
    'store_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedByDeviceIdMeta = const VerificationMeta(
    'updatedByDeviceId',
  );
  @override
  late final GeneratedColumn<String> updatedByDeviceId =
      GeneratedColumn<String>(
        'updated_by_device_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverSeqMeta = const VerificationMeta(
    'serverSeq',
  );
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeName,
    updatedByDeviceId,
    updatedAt,
    serverSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'store_profile';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoreProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_name')) {
      context.handle(
        _storeNameMeta,
        storeName.isAcceptableOrUnknown(data['store_name']!, _storeNameMeta),
      );
    }
    if (data.containsKey('updated_by_device_id')) {
      context.handle(
        _updatedByDeviceIdMeta,
        updatedByDeviceId.isAcceptableOrUnknown(
          data['updated_by_device_id']!,
          _updatedByDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedByDeviceIdMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('server_seq')) {
      context.handle(
        _serverSeqMeta,
        serverSeq.isAcceptableOrUnknown(data['server_seq']!, _serverSeqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoreProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoreProfile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_name'],
      )!,
      updatedByDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by_device_id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      )!,
    );
  }

  @override
  $StoreProfilesTable createAlias(String alias) {
    return $StoreProfilesTable(attachedDatabase, alias);
  }
}

class StoreProfile extends DataClass implements Insertable<StoreProfile> {
  final String id;
  final String storeName;
  final String updatedByDeviceId;
  final int updatedAt;
  final int serverSeq;
  const StoreProfile({
    required this.id,
    required this.storeName,
    required this.updatedByDeviceId,
    required this.updatedAt,
    required this.serverSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_name'] = Variable<String>(storeName);
    map['updated_by_device_id'] = Variable<String>(updatedByDeviceId);
    map['updated_at'] = Variable<int>(updatedAt);
    map['server_seq'] = Variable<int>(serverSeq);
    return map;
  }

  StoreProfilesCompanion toCompanion(bool nullToAbsent) {
    return StoreProfilesCompanion(
      id: Value(id),
      storeName: Value(storeName),
      updatedByDeviceId: Value(updatedByDeviceId),
      updatedAt: Value(updatedAt),
      serverSeq: Value(serverSeq),
    );
  }

  factory StoreProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoreProfile(
      id: serializer.fromJson<String>(json['id']),
      storeName: serializer.fromJson<String>(json['storeName']),
      updatedByDeviceId: serializer.fromJson<String>(json['updatedByDeviceId']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      serverSeq: serializer.fromJson<int>(json['serverSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeName': serializer.toJson<String>(storeName),
      'updatedByDeviceId': serializer.toJson<String>(updatedByDeviceId),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'serverSeq': serializer.toJson<int>(serverSeq),
    };
  }

  StoreProfile copyWith({
    String? id,
    String? storeName,
    String? updatedByDeviceId,
    int? updatedAt,
    int? serverSeq,
  }) => StoreProfile(
    id: id ?? this.id,
    storeName: storeName ?? this.storeName,
    updatedByDeviceId: updatedByDeviceId ?? this.updatedByDeviceId,
    updatedAt: updatedAt ?? this.updatedAt,
    serverSeq: serverSeq ?? this.serverSeq,
  );
  StoreProfile copyWithCompanion(StoreProfilesCompanion data) {
    return StoreProfile(
      id: data.id.present ? data.id.value : this.id,
      storeName: data.storeName.present ? data.storeName.value : this.storeName,
      updatedByDeviceId: data.updatedByDeviceId.present
          ? data.updatedByDeviceId.value
          : this.updatedByDeviceId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoreProfile(')
          ..write('id: $id, ')
          ..write('storeName: $storeName, ')
          ..write('updatedByDeviceId: $updatedByDeviceId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, storeName, updatedByDeviceId, updatedAt, serverSeq);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoreProfile &&
          other.id == this.id &&
          other.storeName == this.storeName &&
          other.updatedByDeviceId == this.updatedByDeviceId &&
          other.updatedAt == this.updatedAt &&
          other.serverSeq == this.serverSeq);
}

class StoreProfilesCompanion extends UpdateCompanion<StoreProfile> {
  final Value<String> id;
  final Value<String> storeName;
  final Value<String> updatedByDeviceId;
  final Value<int> updatedAt;
  final Value<int> serverSeq;
  final Value<int> rowid;
  const StoreProfilesCompanion({
    this.id = const Value.absent(),
    this.storeName = const Value.absent(),
    this.updatedByDeviceId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoreProfilesCompanion.insert({
    required String id,
    this.storeName = const Value.absent(),
    required String updatedByDeviceId,
    required int updatedAt,
    this.serverSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedByDeviceId = Value(updatedByDeviceId),
       updatedAt = Value(updatedAt);
  static Insertable<StoreProfile> custom({
    Expression<String>? id,
    Expression<String>? storeName,
    Expression<String>? updatedByDeviceId,
    Expression<int>? updatedAt,
    Expression<int>? serverSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeName != null) 'store_name': storeName,
      if (updatedByDeviceId != null) 'updated_by_device_id': updatedByDeviceId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoreProfilesCompanion copyWith({
    Value<String>? id,
    Value<String>? storeName,
    Value<String>? updatedByDeviceId,
    Value<int>? updatedAt,
    Value<int>? serverSeq,
    Value<int>? rowid,
  }) {
    return StoreProfilesCompanion(
      id: id ?? this.id,
      storeName: storeName ?? this.storeName,
      updatedByDeviceId: updatedByDeviceId ?? this.updatedByDeviceId,
      updatedAt: updatedAt ?? this.updatedAt,
      serverSeq: serverSeq ?? this.serverSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeName.present) {
      map['store_name'] = Variable<String>(storeName.value);
    }
    if (updatedByDeviceId.present) {
      map['updated_by_device_id'] = Variable<String>(updatedByDeviceId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoreProfilesCompanion(')
          ..write('id: $id, ')
          ..write('storeName: $storeName, ')
          ..write('updatedByDeviceId: $updatedByDeviceId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isBuiltInMeta = const VerificationMeta(
    'isBuiltIn',
  );
  @override
  late final GeneratedColumn<bool> isBuiltIn = GeneratedColumn<bool>(
    'is_built_in',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_built_in" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _builtInKeyMeta = const VerificationMeta(
    'builtInKey',
  );
  @override
  late final GeneratedColumn<String> builtInKey = GeneratedColumn<String>(
    'built_in_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    defaultValue: const Constant(100),
  );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverSeqMeta = const VerificationMeta(
    'serverSeq',
  );
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    iconKey,
    isBuiltIn,
    builtInKey,
    sortOrder,
    isDeleted,
    deletedAt,
    deviceId,
    createdAt,
    updatedAt,
    serverSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_iconKeyMeta);
    }
    if (data.containsKey('is_built_in')) {
      context.handle(
        _isBuiltInMeta,
        isBuiltIn.isAcceptableOrUnknown(data['is_built_in']!, _isBuiltInMeta),
      );
    }
    if (data.containsKey('built_in_key')) {
      context.handle(
        _builtInKeyMeta,
        builtInKey.isAcceptableOrUnknown(
          data['built_in_key']!,
          _builtInKeyMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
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
    if (data.containsKey('server_seq')) {
      context.handle(
        _serverSeqMeta,
        serverSeq.isAcceptableOrUnknown(data['server_seq']!, _serverSeqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      )!,
      isBuiltIn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_built_in'],
      )!,
      builtInKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}built_in_key'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class Category extends DataClass implements Insertable<Category> {
  final String id;
  final String name;
  final String iconKey;
  final bool isBuiltIn;
  final String? builtInKey;
  final int sortOrder;
  final bool isDeleted;
  final int? deletedAt;
  final String deviceId;
  final int createdAt;
  final int updatedAt;
  final int serverSeq;
  const Category({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.isBuiltIn,
    this.builtInKey,
    required this.sortOrder,
    required this.isDeleted,
    this.deletedAt,
    required this.deviceId,
    required this.createdAt,
    required this.updatedAt,
    required this.serverSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['icon_key'] = Variable<String>(iconKey);
    map['is_built_in'] = Variable<bool>(isBuiltIn);
    if (!nullToAbsent || builtInKey != null) {
      map['built_in_key'] = Variable<String>(builtInKey);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['device_id'] = Variable<String>(deviceId);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['server_seq'] = Variable<int>(serverSeq);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      name: Value(name),
      iconKey: Value(iconKey),
      isBuiltIn: Value(isBuiltIn),
      builtInKey: builtInKey == null && nullToAbsent
          ? const Value.absent()
          : Value(builtInKey),
      sortOrder: Value(sortOrder),
      isDeleted: Value(isDeleted),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      deviceId: Value(deviceId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      serverSeq: Value(serverSeq),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      isBuiltIn: serializer.fromJson<bool>(json['isBuiltIn']),
      builtInKey: serializer.fromJson<String?>(json['builtInKey']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      serverSeq: serializer.fromJson<int>(json['serverSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'iconKey': serializer.toJson<String>(iconKey),
      'isBuiltIn': serializer.toJson<bool>(isBuiltIn),
      'builtInKey': serializer.toJson<String?>(builtInKey),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'deviceId': serializer.toJson<String>(deviceId),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'serverSeq': serializer.toJson<int>(serverSeq),
    };
  }

  Category copyWith({
    String? id,
    String? name,
    String? iconKey,
    bool? isBuiltIn,
    Value<String?> builtInKey = const Value.absent(),
    int? sortOrder,
    bool? isDeleted,
    Value<int?> deletedAt = const Value.absent(),
    String? deviceId,
    int? createdAt,
    int? updatedAt,
    int? serverSeq,
  }) => Category(
    id: id ?? this.id,
    name: name ?? this.name,
    iconKey: iconKey ?? this.iconKey,
    isBuiltIn: isBuiltIn ?? this.isBuiltIn,
    builtInKey: builtInKey.present ? builtInKey.value : this.builtInKey,
    sortOrder: sortOrder ?? this.sortOrder,
    isDeleted: isDeleted ?? this.isDeleted,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    deviceId: deviceId ?? this.deviceId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    serverSeq: serverSeq ?? this.serverSeq,
  );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      isBuiltIn: data.isBuiltIn.present ? data.isBuiltIn.value : this.isBuiltIn,
      builtInKey: data.builtInKey.present
          ? data.builtInKey.value
          : this.builtInKey,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('iconKey: $iconKey, ')
          ..write('isBuiltIn: $isBuiltIn, ')
          ..write('builtInKey: $builtInKey, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    iconKey,
    isBuiltIn,
    builtInKey,
    sortOrder,
    isDeleted,
    deletedAt,
    deviceId,
    createdAt,
    updatedAt,
    serverSeq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.id == this.id &&
          other.name == this.name &&
          other.iconKey == this.iconKey &&
          other.isBuiltIn == this.isBuiltIn &&
          other.builtInKey == this.builtInKey &&
          other.sortOrder == this.sortOrder &&
          other.isDeleted == this.isDeleted &&
          other.deletedAt == this.deletedAt &&
          other.deviceId == this.deviceId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverSeq == this.serverSeq);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> iconKey;
  final Value<bool> isBuiltIn;
  final Value<String?> builtInKey;
  final Value<int> sortOrder;
  final Value<bool> isDeleted;
  final Value<int?> deletedAt;
  final Value<String> deviceId;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> serverSeq;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.isBuiltIn = const Value.absent(),
    this.builtInKey = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String name,
    required String iconKey,
    this.isBuiltIn = const Value.absent(),
    this.builtInKey = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String deviceId,
    required int createdAt,
    required int updatedAt,
    this.serverSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       iconKey = Value(iconKey),
       deviceId = Value(deviceId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Category> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? iconKey,
    Expression<bool>? isBuiltIn,
    Expression<String>? builtInKey,
    Expression<int>? sortOrder,
    Expression<bool>? isDeleted,
    Expression<int>? deletedAt,
    Expression<String>? deviceId,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? serverSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (iconKey != null) 'icon_key': iconKey,
      if (isBuiltIn != null) 'is_built_in': isBuiltIn,
      if (builtInKey != null) 'built_in_key': builtInKey,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (deviceId != null) 'device_id': deviceId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? iconKey,
    Value<bool>? isBuiltIn,
    Value<String?>? builtInKey,
    Value<int>? sortOrder,
    Value<bool>? isDeleted,
    Value<int?>? deletedAt,
    Value<String>? deviceId,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? serverSeq,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
      builtInKey: builtInKey ?? this.builtInKey,
      sortOrder: sortOrder ?? this.sortOrder,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      deviceId: deviceId ?? this.deviceId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverSeq: serverSeq ?? this.serverSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (isBuiltIn.present) {
      map['is_built_in'] = Variable<bool>(isBuiltIn.value);
    }
    if (builtInKey.present) {
      map['built_in_key'] = Variable<String>(builtInKey.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('iconKey: $iconKey, ')
          ..write('isBuiltIn: $isBuiltIn, ')
          ..write('builtInKey: $builtInKey, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ItemsTable extends Items with TableInfo<$ItemsTable, Item> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id)',
    ),
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoHashMeta = const VerificationMeta(
    'photoHash',
  );
  @override
  late final GeneratedColumn<String> photoHash = GeneratedColumn<String>(
    'photo_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sellingPriceCentavosMeta =
      const VerificationMeta('sellingPriceCentavos');
  @override
  late final GeneratedColumn<int> sellingPriceCentavos = GeneratedColumn<int>(
    'selling_price_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costPriceCentavosMeta = const VerificationMeta(
    'costPriceCentavos',
  );
  @override
  late final GeneratedColumn<int> costPriceCentavos = GeneratedColumn<int>(
    'cost_price_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hasPackOptionMeta = const VerificationMeta(
    'hasPackOption',
  );
  @override
  late final GeneratedColumn<bool> hasPackOption = GeneratedColumn<bool>(
    'has_pack_option',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_pack_option" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _piecesPerPackMeta = const VerificationMeta(
    'piecesPerPack',
  );
  @override
  late final GeneratedColumn<int> piecesPerPack = GeneratedColumn<int>(
    'pieces_per_pack',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _packSellingPriceCentavosMeta =
      const VerificationMeta('packSellingPriceCentavos');
  @override
  late final GeneratedColumn<int> packSellingPriceCentavos =
      GeneratedColumn<int>(
        'pack_selling_price_centavos',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _packCostPriceCentavosMeta =
      const VerificationMeta('packCostPriceCentavos');
  @override
  late final GeneratedColumn<int> packCostPriceCentavos = GeneratedColumn<int>(
    'pack_cost_price_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lowStockThresholdMeta = const VerificationMeta(
    'lowStockThreshold',
  );
  @override
  late final GeneratedColumn<int> lowStockThreshold = GeneratedColumn<int>(
    'low_stock_threshold',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(5),
  );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restoredAtMeta = const VerificationMeta(
    'restoredAt',
  );
  @override
  late final GeneratedColumn<int> restoredAt = GeneratedColumn<int>(
    'restored_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverSeqMeta = const VerificationMeta(
    'serverSeq',
  );
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    categoryId,
    photoPath,
    photoHash,
    sellingPriceCentavos,
    costPriceCentavos,
    hasPackOption,
    piecesPerPack,
    packSellingPriceCentavos,
    packCostPriceCentavos,
    lowStockThreshold,
    isDeleted,
    deletedAt,
    restoredAt,
    deviceId,
    createdAt,
    updatedAt,
    serverSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'items';
  @override
  VerificationContext validateIntegrity(
    Insertable<Item> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('photo_hash')) {
      context.handle(
        _photoHashMeta,
        photoHash.isAcceptableOrUnknown(data['photo_hash']!, _photoHashMeta),
      );
    }
    if (data.containsKey('selling_price_centavos')) {
      context.handle(
        _sellingPriceCentavosMeta,
        sellingPriceCentavos.isAcceptableOrUnknown(
          data['selling_price_centavos']!,
          _sellingPriceCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sellingPriceCentavosMeta);
    }
    if (data.containsKey('cost_price_centavos')) {
      context.handle(
        _costPriceCentavosMeta,
        costPriceCentavos.isAcceptableOrUnknown(
          data['cost_price_centavos']!,
          _costPriceCentavosMeta,
        ),
      );
    }
    if (data.containsKey('has_pack_option')) {
      context.handle(
        _hasPackOptionMeta,
        hasPackOption.isAcceptableOrUnknown(
          data['has_pack_option']!,
          _hasPackOptionMeta,
        ),
      );
    }
    if (data.containsKey('pieces_per_pack')) {
      context.handle(
        _piecesPerPackMeta,
        piecesPerPack.isAcceptableOrUnknown(
          data['pieces_per_pack']!,
          _piecesPerPackMeta,
        ),
      );
    }
    if (data.containsKey('pack_selling_price_centavos')) {
      context.handle(
        _packSellingPriceCentavosMeta,
        packSellingPriceCentavos.isAcceptableOrUnknown(
          data['pack_selling_price_centavos']!,
          _packSellingPriceCentavosMeta,
        ),
      );
    }
    if (data.containsKey('pack_cost_price_centavos')) {
      context.handle(
        _packCostPriceCentavosMeta,
        packCostPriceCentavos.isAcceptableOrUnknown(
          data['pack_cost_price_centavos']!,
          _packCostPriceCentavosMeta,
        ),
      );
    }
    if (data.containsKey('low_stock_threshold')) {
      context.handle(
        _lowStockThresholdMeta,
        lowStockThreshold.isAcceptableOrUnknown(
          data['low_stock_threshold']!,
          _lowStockThresholdMeta,
        ),
      );
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('restored_at')) {
      context.handle(
        _restoredAtMeta,
        restoredAt.isAcceptableOrUnknown(data['restored_at']!, _restoredAtMeta),
      );
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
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
    if (data.containsKey('server_seq')) {
      context.handle(
        _serverSeqMeta,
        serverSeq.isAcceptableOrUnknown(data['server_seq']!, _serverSeqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Item map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Item(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      photoHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_hash'],
      ),
      sellingPriceCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}selling_price_centavos'],
      )!,
      costPriceCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost_price_centavos'],
      ),
      hasPackOption: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_pack_option'],
      )!,
      piecesPerPack: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pieces_per_pack'],
      ),
      packSellingPriceCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pack_selling_price_centavos'],
      ),
      packCostPriceCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pack_cost_price_centavos'],
      ),
      lowStockThreshold: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}low_stock_threshold'],
      )!,
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      restoredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}restored_at'],
      ),
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      )!,
    );
  }

  @override
  $ItemsTable createAlias(String alias) {
    return $ItemsTable(attachedDatabase, alias);
  }
}

class Item extends DataClass implements Insertable<Item> {
  final String id;
  final String name;
  final String categoryId;
  final String? photoPath;
  final String? photoHash;
  final int sellingPriceCentavos;
  final int? costPriceCentavos;
  final bool hasPackOption;
  final int? piecesPerPack;
  final int? packSellingPriceCentavos;
  final int? packCostPriceCentavos;
  final int lowStockThreshold;
  final bool isDeleted;
  final int? deletedAt;
  final int? restoredAt;
  final String deviceId;
  final int createdAt;
  final int updatedAt;
  final int serverSeq;
  const Item({
    required this.id,
    required this.name,
    required this.categoryId,
    this.photoPath,
    this.photoHash,
    required this.sellingPriceCentavos,
    this.costPriceCentavos,
    required this.hasPackOption,
    this.piecesPerPack,
    this.packSellingPriceCentavos,
    this.packCostPriceCentavos,
    required this.lowStockThreshold,
    required this.isDeleted,
    this.deletedAt,
    this.restoredAt,
    required this.deviceId,
    required this.createdAt,
    required this.updatedAt,
    required this.serverSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['category_id'] = Variable<String>(categoryId);
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    if (!nullToAbsent || photoHash != null) {
      map['photo_hash'] = Variable<String>(photoHash);
    }
    map['selling_price_centavos'] = Variable<int>(sellingPriceCentavos);
    if (!nullToAbsent || costPriceCentavos != null) {
      map['cost_price_centavos'] = Variable<int>(costPriceCentavos);
    }
    map['has_pack_option'] = Variable<bool>(hasPackOption);
    if (!nullToAbsent || piecesPerPack != null) {
      map['pieces_per_pack'] = Variable<int>(piecesPerPack);
    }
    if (!nullToAbsent || packSellingPriceCentavos != null) {
      map['pack_selling_price_centavos'] = Variable<int>(
        packSellingPriceCentavos,
      );
    }
    if (!nullToAbsent || packCostPriceCentavos != null) {
      map['pack_cost_price_centavos'] = Variable<int>(packCostPriceCentavos);
    }
    map['low_stock_threshold'] = Variable<int>(lowStockThreshold);
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    if (!nullToAbsent || restoredAt != null) {
      map['restored_at'] = Variable<int>(restoredAt);
    }
    map['device_id'] = Variable<String>(deviceId);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['server_seq'] = Variable<int>(serverSeq);
    return map;
  }

  ItemsCompanion toCompanion(bool nullToAbsent) {
    return ItemsCompanion(
      id: Value(id),
      name: Value(name),
      categoryId: Value(categoryId),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      photoHash: photoHash == null && nullToAbsent
          ? const Value.absent()
          : Value(photoHash),
      sellingPriceCentavos: Value(sellingPriceCentavos),
      costPriceCentavos: costPriceCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(costPriceCentavos),
      hasPackOption: Value(hasPackOption),
      piecesPerPack: piecesPerPack == null && nullToAbsent
          ? const Value.absent()
          : Value(piecesPerPack),
      packSellingPriceCentavos: packSellingPriceCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(packSellingPriceCentavos),
      packCostPriceCentavos: packCostPriceCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(packCostPriceCentavos),
      lowStockThreshold: Value(lowStockThreshold),
      isDeleted: Value(isDeleted),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      restoredAt: restoredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(restoredAt),
      deviceId: Value(deviceId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      serverSeq: Value(serverSeq),
    );
  }

  factory Item.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Item(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      photoHash: serializer.fromJson<String?>(json['photoHash']),
      sellingPriceCentavos: serializer.fromJson<int>(
        json['sellingPriceCentavos'],
      ),
      costPriceCentavos: serializer.fromJson<int?>(json['costPriceCentavos']),
      hasPackOption: serializer.fromJson<bool>(json['hasPackOption']),
      piecesPerPack: serializer.fromJson<int?>(json['piecesPerPack']),
      packSellingPriceCentavos: serializer.fromJson<int?>(
        json['packSellingPriceCentavos'],
      ),
      packCostPriceCentavos: serializer.fromJson<int?>(
        json['packCostPriceCentavos'],
      ),
      lowStockThreshold: serializer.fromJson<int>(json['lowStockThreshold']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      restoredAt: serializer.fromJson<int?>(json['restoredAt']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      serverSeq: serializer.fromJson<int>(json['serverSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'categoryId': serializer.toJson<String>(categoryId),
      'photoPath': serializer.toJson<String?>(photoPath),
      'photoHash': serializer.toJson<String?>(photoHash),
      'sellingPriceCentavos': serializer.toJson<int>(sellingPriceCentavos),
      'costPriceCentavos': serializer.toJson<int?>(costPriceCentavos),
      'hasPackOption': serializer.toJson<bool>(hasPackOption),
      'piecesPerPack': serializer.toJson<int?>(piecesPerPack),
      'packSellingPriceCentavos': serializer.toJson<int?>(
        packSellingPriceCentavos,
      ),
      'packCostPriceCentavos': serializer.toJson<int?>(packCostPriceCentavos),
      'lowStockThreshold': serializer.toJson<int>(lowStockThreshold),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'restoredAt': serializer.toJson<int?>(restoredAt),
      'deviceId': serializer.toJson<String>(deviceId),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'serverSeq': serializer.toJson<int>(serverSeq),
    };
  }

  Item copyWith({
    String? id,
    String? name,
    String? categoryId,
    Value<String?> photoPath = const Value.absent(),
    Value<String?> photoHash = const Value.absent(),
    int? sellingPriceCentavos,
    Value<int?> costPriceCentavos = const Value.absent(),
    bool? hasPackOption,
    Value<int?> piecesPerPack = const Value.absent(),
    Value<int?> packSellingPriceCentavos = const Value.absent(),
    Value<int?> packCostPriceCentavos = const Value.absent(),
    int? lowStockThreshold,
    bool? isDeleted,
    Value<int?> deletedAt = const Value.absent(),
    Value<int?> restoredAt = const Value.absent(),
    String? deviceId,
    int? createdAt,
    int? updatedAt,
    int? serverSeq,
  }) => Item(
    id: id ?? this.id,
    name: name ?? this.name,
    categoryId: categoryId ?? this.categoryId,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    photoHash: photoHash.present ? photoHash.value : this.photoHash,
    sellingPriceCentavos: sellingPriceCentavos ?? this.sellingPriceCentavos,
    costPriceCentavos: costPriceCentavos.present
        ? costPriceCentavos.value
        : this.costPriceCentavos,
    hasPackOption: hasPackOption ?? this.hasPackOption,
    piecesPerPack: piecesPerPack.present
        ? piecesPerPack.value
        : this.piecesPerPack,
    packSellingPriceCentavos: packSellingPriceCentavos.present
        ? packSellingPriceCentavos.value
        : this.packSellingPriceCentavos,
    packCostPriceCentavos: packCostPriceCentavos.present
        ? packCostPriceCentavos.value
        : this.packCostPriceCentavos,
    lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
    isDeleted: isDeleted ?? this.isDeleted,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    restoredAt: restoredAt.present ? restoredAt.value : this.restoredAt,
    deviceId: deviceId ?? this.deviceId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    serverSeq: serverSeq ?? this.serverSeq,
  );
  Item copyWithCompanion(ItemsCompanion data) {
    return Item(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      photoHash: data.photoHash.present ? data.photoHash.value : this.photoHash,
      sellingPriceCentavos: data.sellingPriceCentavos.present
          ? data.sellingPriceCentavos.value
          : this.sellingPriceCentavos,
      costPriceCentavos: data.costPriceCentavos.present
          ? data.costPriceCentavos.value
          : this.costPriceCentavos,
      hasPackOption: data.hasPackOption.present
          ? data.hasPackOption.value
          : this.hasPackOption,
      piecesPerPack: data.piecesPerPack.present
          ? data.piecesPerPack.value
          : this.piecesPerPack,
      packSellingPriceCentavos: data.packSellingPriceCentavos.present
          ? data.packSellingPriceCentavos.value
          : this.packSellingPriceCentavos,
      packCostPriceCentavos: data.packCostPriceCentavos.present
          ? data.packCostPriceCentavos.value
          : this.packCostPriceCentavos,
      lowStockThreshold: data.lowStockThreshold.present
          ? data.lowStockThreshold.value
          : this.lowStockThreshold,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      restoredAt: data.restoredAt.present
          ? data.restoredAt.value
          : this.restoredAt,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Item(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('categoryId: $categoryId, ')
          ..write('photoPath: $photoPath, ')
          ..write('photoHash: $photoHash, ')
          ..write('sellingPriceCentavos: $sellingPriceCentavos, ')
          ..write('costPriceCentavos: $costPriceCentavos, ')
          ..write('hasPackOption: $hasPackOption, ')
          ..write('piecesPerPack: $piecesPerPack, ')
          ..write('packSellingPriceCentavos: $packSellingPriceCentavos, ')
          ..write('packCostPriceCentavos: $packCostPriceCentavos, ')
          ..write('lowStockThreshold: $lowStockThreshold, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('restoredAt: $restoredAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    categoryId,
    photoPath,
    photoHash,
    sellingPriceCentavos,
    costPriceCentavos,
    hasPackOption,
    piecesPerPack,
    packSellingPriceCentavos,
    packCostPriceCentavos,
    lowStockThreshold,
    isDeleted,
    deletedAt,
    restoredAt,
    deviceId,
    createdAt,
    updatedAt,
    serverSeq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Item &&
          other.id == this.id &&
          other.name == this.name &&
          other.categoryId == this.categoryId &&
          other.photoPath == this.photoPath &&
          other.photoHash == this.photoHash &&
          other.sellingPriceCentavos == this.sellingPriceCentavos &&
          other.costPriceCentavos == this.costPriceCentavos &&
          other.hasPackOption == this.hasPackOption &&
          other.piecesPerPack == this.piecesPerPack &&
          other.packSellingPriceCentavos == this.packSellingPriceCentavos &&
          other.packCostPriceCentavos == this.packCostPriceCentavos &&
          other.lowStockThreshold == this.lowStockThreshold &&
          other.isDeleted == this.isDeleted &&
          other.deletedAt == this.deletedAt &&
          other.restoredAt == this.restoredAt &&
          other.deviceId == this.deviceId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverSeq == this.serverSeq);
}

class ItemsCompanion extends UpdateCompanion<Item> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> categoryId;
  final Value<String?> photoPath;
  final Value<String?> photoHash;
  final Value<int> sellingPriceCentavos;
  final Value<int?> costPriceCentavos;
  final Value<bool> hasPackOption;
  final Value<int?> piecesPerPack;
  final Value<int?> packSellingPriceCentavos;
  final Value<int?> packCostPriceCentavos;
  final Value<int> lowStockThreshold;
  final Value<bool> isDeleted;
  final Value<int?> deletedAt;
  final Value<int?> restoredAt;
  final Value<String> deviceId;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> serverSeq;
  final Value<int> rowid;
  const ItemsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.photoHash = const Value.absent(),
    this.sellingPriceCentavos = const Value.absent(),
    this.costPriceCentavos = const Value.absent(),
    this.hasPackOption = const Value.absent(),
    this.piecesPerPack = const Value.absent(),
    this.packSellingPriceCentavos = const Value.absent(),
    this.packCostPriceCentavos = const Value.absent(),
    this.lowStockThreshold = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.restoredAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItemsCompanion.insert({
    required String id,
    required String name,
    required String categoryId,
    this.photoPath = const Value.absent(),
    this.photoHash = const Value.absent(),
    required int sellingPriceCentavos,
    this.costPriceCentavos = const Value.absent(),
    this.hasPackOption = const Value.absent(),
    this.piecesPerPack = const Value.absent(),
    this.packSellingPriceCentavos = const Value.absent(),
    this.packCostPriceCentavos = const Value.absent(),
    this.lowStockThreshold = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.restoredAt = const Value.absent(),
    required String deviceId,
    required int createdAt,
    required int updatedAt,
    this.serverSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       categoryId = Value(categoryId),
       sellingPriceCentavos = Value(sellingPriceCentavos),
       deviceId = Value(deviceId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Item> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? categoryId,
    Expression<String>? photoPath,
    Expression<String>? photoHash,
    Expression<int>? sellingPriceCentavos,
    Expression<int>? costPriceCentavos,
    Expression<bool>? hasPackOption,
    Expression<int>? piecesPerPack,
    Expression<int>? packSellingPriceCentavos,
    Expression<int>? packCostPriceCentavos,
    Expression<int>? lowStockThreshold,
    Expression<bool>? isDeleted,
    Expression<int>? deletedAt,
    Expression<int>? restoredAt,
    Expression<String>? deviceId,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? serverSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (categoryId != null) 'category_id': categoryId,
      if (photoPath != null) 'photo_path': photoPath,
      if (photoHash != null) 'photo_hash': photoHash,
      if (sellingPriceCentavos != null)
        'selling_price_centavos': sellingPriceCentavos,
      if (costPriceCentavos != null) 'cost_price_centavos': costPriceCentavos,
      if (hasPackOption != null) 'has_pack_option': hasPackOption,
      if (piecesPerPack != null) 'pieces_per_pack': piecesPerPack,
      if (packSellingPriceCentavos != null)
        'pack_selling_price_centavos': packSellingPriceCentavos,
      if (packCostPriceCentavos != null)
        'pack_cost_price_centavos': packCostPriceCentavos,
      if (lowStockThreshold != null) 'low_stock_threshold': lowStockThreshold,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (restoredAt != null) 'restored_at': restoredAt,
      if (deviceId != null) 'device_id': deviceId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? categoryId,
    Value<String?>? photoPath,
    Value<String?>? photoHash,
    Value<int>? sellingPriceCentavos,
    Value<int?>? costPriceCentavos,
    Value<bool>? hasPackOption,
    Value<int?>? piecesPerPack,
    Value<int?>? packSellingPriceCentavos,
    Value<int?>? packCostPriceCentavos,
    Value<int>? lowStockThreshold,
    Value<bool>? isDeleted,
    Value<int?>? deletedAt,
    Value<int?>? restoredAt,
    Value<String>? deviceId,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? serverSeq,
    Value<int>? rowid,
  }) {
    return ItemsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      photoPath: photoPath ?? this.photoPath,
      photoHash: photoHash ?? this.photoHash,
      sellingPriceCentavos: sellingPriceCentavos ?? this.sellingPriceCentavos,
      costPriceCentavos: costPriceCentavos ?? this.costPriceCentavos,
      hasPackOption: hasPackOption ?? this.hasPackOption,
      piecesPerPack: piecesPerPack ?? this.piecesPerPack,
      packSellingPriceCentavos:
          packSellingPriceCentavos ?? this.packSellingPriceCentavos,
      packCostPriceCentavos:
          packCostPriceCentavos ?? this.packCostPriceCentavos,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      restoredAt: restoredAt ?? this.restoredAt,
      deviceId: deviceId ?? this.deviceId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverSeq: serverSeq ?? this.serverSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (photoHash.present) {
      map['photo_hash'] = Variable<String>(photoHash.value);
    }
    if (sellingPriceCentavos.present) {
      map['selling_price_centavos'] = Variable<int>(sellingPriceCentavos.value);
    }
    if (costPriceCentavos.present) {
      map['cost_price_centavos'] = Variable<int>(costPriceCentavos.value);
    }
    if (hasPackOption.present) {
      map['has_pack_option'] = Variable<bool>(hasPackOption.value);
    }
    if (piecesPerPack.present) {
      map['pieces_per_pack'] = Variable<int>(piecesPerPack.value);
    }
    if (packSellingPriceCentavos.present) {
      map['pack_selling_price_centavos'] = Variable<int>(
        packSellingPriceCentavos.value,
      );
    }
    if (packCostPriceCentavos.present) {
      map['pack_cost_price_centavos'] = Variable<int>(
        packCostPriceCentavos.value,
      );
    }
    if (lowStockThreshold.present) {
      map['low_stock_threshold'] = Variable<int>(lowStockThreshold.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (restoredAt.present) {
      map['restored_at'] = Variable<int>(restoredAt.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('categoryId: $categoryId, ')
          ..write('photoPath: $photoPath, ')
          ..write('photoHash: $photoHash, ')
          ..write('sellingPriceCentavos: $sellingPriceCentavos, ')
          ..write('costPriceCentavos: $costPriceCentavos, ')
          ..write('hasPackOption: $hasPackOption, ')
          ..write('piecesPerPack: $piecesPerPack, ')
          ..write('packSellingPriceCentavos: $packSellingPriceCentavos, ')
          ..write('packCostPriceCentavos: $packCostPriceCentavos, ')
          ..write('lowStockThreshold: $lowStockThreshold, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('restoredAt: $restoredAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SalesTable extends Sales with TableInfo<$SalesTable, Sale> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SalesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _soldAtMeta = const VerificationMeta('soldAt');
  @override
  late final GeneratedColumn<int> soldAt = GeneratedColumn<int>(
    'sold_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalCentavosMeta = const VerificationMeta(
    'totalCentavos',
  );
  @override
  late final GeneratedColumn<int> totalCentavos = GeneratedColumn<int>(
    'total_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cashReceivedCentavosMeta =
      const VerificationMeta('cashReceivedCentavos');
  @override
  late final GeneratedColumn<int> cashReceivedCentavos = GeneratedColumn<int>(
    'cash_received_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _changeCentavosMeta = const VerificationMeta(
    'changeCentavos',
  );
  @override
  late final GeneratedColumn<int> changeCentavos = GeneratedColumn<int>(
    'change_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isVoidedMeta = const VerificationMeta(
    'isVoided',
  );
  @override
  late final GeneratedColumn<bool> isVoided = GeneratedColumn<bool>(
    'is_voided',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_voided" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _voidedAtMeta = const VerificationMeta(
    'voidedAt',
  );
  @override
  late final GeneratedColumn<int> voidedAt = GeneratedColumn<int>(
    'voided_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _voidedByDeviceIdMeta = const VerificationMeta(
    'voidedByDeviceId',
  );
  @override
  late final GeneratedColumn<String> voidedByDeviceId = GeneratedColumn<String>(
    'voided_by_device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverSeqMeta = const VerificationMeta(
    'serverSeq',
  );
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    soldAt,
    totalCentavos,
    cashReceivedCentavos,
    changeCentavos,
    isVoided,
    voidedAt,
    voidedByDeviceId,
    deviceId,
    createdAt,
    updatedAt,
    serverSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sales';
  @override
  VerificationContext validateIntegrity(
    Insertable<Sale> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sold_at')) {
      context.handle(
        _soldAtMeta,
        soldAt.isAcceptableOrUnknown(data['sold_at']!, _soldAtMeta),
      );
    } else if (isInserting) {
      context.missing(_soldAtMeta);
    }
    if (data.containsKey('total_centavos')) {
      context.handle(
        _totalCentavosMeta,
        totalCentavos.isAcceptableOrUnknown(
          data['total_centavos']!,
          _totalCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalCentavosMeta);
    }
    if (data.containsKey('cash_received_centavos')) {
      context.handle(
        _cashReceivedCentavosMeta,
        cashReceivedCentavos.isAcceptableOrUnknown(
          data['cash_received_centavos']!,
          _cashReceivedCentavosMeta,
        ),
      );
    }
    if (data.containsKey('change_centavos')) {
      context.handle(
        _changeCentavosMeta,
        changeCentavos.isAcceptableOrUnknown(
          data['change_centavos']!,
          _changeCentavosMeta,
        ),
      );
    }
    if (data.containsKey('is_voided')) {
      context.handle(
        _isVoidedMeta,
        isVoided.isAcceptableOrUnknown(data['is_voided']!, _isVoidedMeta),
      );
    }
    if (data.containsKey('voided_at')) {
      context.handle(
        _voidedAtMeta,
        voidedAt.isAcceptableOrUnknown(data['voided_at']!, _voidedAtMeta),
      );
    }
    if (data.containsKey('voided_by_device_id')) {
      context.handle(
        _voidedByDeviceIdMeta,
        voidedByDeviceId.isAcceptableOrUnknown(
          data['voided_by_device_id']!,
          _voidedByDeviceIdMeta,
        ),
      );
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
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
    if (data.containsKey('server_seq')) {
      context.handle(
        _serverSeqMeta,
        serverSeq.isAcceptableOrUnknown(data['server_seq']!, _serverSeqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Sale map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Sale(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      soldAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sold_at'],
      )!,
      totalCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_centavos'],
      )!,
      cashReceivedCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cash_received_centavos'],
      ),
      changeCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}change_centavos'],
      ),
      isVoided: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_voided'],
      )!,
      voidedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}voided_at'],
      ),
      voidedByDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}voided_by_device_id'],
      ),
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      )!,
    );
  }

  @override
  $SalesTable createAlias(String alias) {
    return $SalesTable(attachedDatabase, alias);
  }
}

class Sale extends DataClass implements Insertable<Sale> {
  final String id;
  final int soldAt;
  final int totalCentavos;
  final int? cashReceivedCentavos;
  final int? changeCentavos;
  final bool isVoided;
  final int? voidedAt;
  final String? voidedByDeviceId;
  final String deviceId;
  final int createdAt;
  final int updatedAt;
  final int serverSeq;
  const Sale({
    required this.id,
    required this.soldAt,
    required this.totalCentavos,
    this.cashReceivedCentavos,
    this.changeCentavos,
    required this.isVoided,
    this.voidedAt,
    this.voidedByDeviceId,
    required this.deviceId,
    required this.createdAt,
    required this.updatedAt,
    required this.serverSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sold_at'] = Variable<int>(soldAt);
    map['total_centavos'] = Variable<int>(totalCentavos);
    if (!nullToAbsent || cashReceivedCentavos != null) {
      map['cash_received_centavos'] = Variable<int>(cashReceivedCentavos);
    }
    if (!nullToAbsent || changeCentavos != null) {
      map['change_centavos'] = Variable<int>(changeCentavos);
    }
    map['is_voided'] = Variable<bool>(isVoided);
    if (!nullToAbsent || voidedAt != null) {
      map['voided_at'] = Variable<int>(voidedAt);
    }
    if (!nullToAbsent || voidedByDeviceId != null) {
      map['voided_by_device_id'] = Variable<String>(voidedByDeviceId);
    }
    map['device_id'] = Variable<String>(deviceId);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['server_seq'] = Variable<int>(serverSeq);
    return map;
  }

  SalesCompanion toCompanion(bool nullToAbsent) {
    return SalesCompanion(
      id: Value(id),
      soldAt: Value(soldAt),
      totalCentavos: Value(totalCentavos),
      cashReceivedCentavos: cashReceivedCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(cashReceivedCentavos),
      changeCentavos: changeCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(changeCentavos),
      isVoided: Value(isVoided),
      voidedAt: voidedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(voidedAt),
      voidedByDeviceId: voidedByDeviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(voidedByDeviceId),
      deviceId: Value(deviceId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      serverSeq: Value(serverSeq),
    );
  }

  factory Sale.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sale(
      id: serializer.fromJson<String>(json['id']),
      soldAt: serializer.fromJson<int>(json['soldAt']),
      totalCentavos: serializer.fromJson<int>(json['totalCentavos']),
      cashReceivedCentavos: serializer.fromJson<int?>(
        json['cashReceivedCentavos'],
      ),
      changeCentavos: serializer.fromJson<int?>(json['changeCentavos']),
      isVoided: serializer.fromJson<bool>(json['isVoided']),
      voidedAt: serializer.fromJson<int?>(json['voidedAt']),
      voidedByDeviceId: serializer.fromJson<String?>(json['voidedByDeviceId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      serverSeq: serializer.fromJson<int>(json['serverSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'soldAt': serializer.toJson<int>(soldAt),
      'totalCentavos': serializer.toJson<int>(totalCentavos),
      'cashReceivedCentavos': serializer.toJson<int?>(cashReceivedCentavos),
      'changeCentavos': serializer.toJson<int?>(changeCentavos),
      'isVoided': serializer.toJson<bool>(isVoided),
      'voidedAt': serializer.toJson<int?>(voidedAt),
      'voidedByDeviceId': serializer.toJson<String?>(voidedByDeviceId),
      'deviceId': serializer.toJson<String>(deviceId),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'serverSeq': serializer.toJson<int>(serverSeq),
    };
  }

  Sale copyWith({
    String? id,
    int? soldAt,
    int? totalCentavos,
    Value<int?> cashReceivedCentavos = const Value.absent(),
    Value<int?> changeCentavos = const Value.absent(),
    bool? isVoided,
    Value<int?> voidedAt = const Value.absent(),
    Value<String?> voidedByDeviceId = const Value.absent(),
    String? deviceId,
    int? createdAt,
    int? updatedAt,
    int? serverSeq,
  }) => Sale(
    id: id ?? this.id,
    soldAt: soldAt ?? this.soldAt,
    totalCentavos: totalCentavos ?? this.totalCentavos,
    cashReceivedCentavos: cashReceivedCentavos.present
        ? cashReceivedCentavos.value
        : this.cashReceivedCentavos,
    changeCentavos: changeCentavos.present
        ? changeCentavos.value
        : this.changeCentavos,
    isVoided: isVoided ?? this.isVoided,
    voidedAt: voidedAt.present ? voidedAt.value : this.voidedAt,
    voidedByDeviceId: voidedByDeviceId.present
        ? voidedByDeviceId.value
        : this.voidedByDeviceId,
    deviceId: deviceId ?? this.deviceId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    serverSeq: serverSeq ?? this.serverSeq,
  );
  Sale copyWithCompanion(SalesCompanion data) {
    return Sale(
      id: data.id.present ? data.id.value : this.id,
      soldAt: data.soldAt.present ? data.soldAt.value : this.soldAt,
      totalCentavos: data.totalCentavos.present
          ? data.totalCentavos.value
          : this.totalCentavos,
      cashReceivedCentavos: data.cashReceivedCentavos.present
          ? data.cashReceivedCentavos.value
          : this.cashReceivedCentavos,
      changeCentavos: data.changeCentavos.present
          ? data.changeCentavos.value
          : this.changeCentavos,
      isVoided: data.isVoided.present ? data.isVoided.value : this.isVoided,
      voidedAt: data.voidedAt.present ? data.voidedAt.value : this.voidedAt,
      voidedByDeviceId: data.voidedByDeviceId.present
          ? data.voidedByDeviceId.value
          : this.voidedByDeviceId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sale(')
          ..write('id: $id, ')
          ..write('soldAt: $soldAt, ')
          ..write('totalCentavos: $totalCentavos, ')
          ..write('cashReceivedCentavos: $cashReceivedCentavos, ')
          ..write('changeCentavos: $changeCentavos, ')
          ..write('isVoided: $isVoided, ')
          ..write('voidedAt: $voidedAt, ')
          ..write('voidedByDeviceId: $voidedByDeviceId, ')
          ..write('deviceId: $deviceId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    soldAt,
    totalCentavos,
    cashReceivedCentavos,
    changeCentavos,
    isVoided,
    voidedAt,
    voidedByDeviceId,
    deviceId,
    createdAt,
    updatedAt,
    serverSeq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sale &&
          other.id == this.id &&
          other.soldAt == this.soldAt &&
          other.totalCentavos == this.totalCentavos &&
          other.cashReceivedCentavos == this.cashReceivedCentavos &&
          other.changeCentavos == this.changeCentavos &&
          other.isVoided == this.isVoided &&
          other.voidedAt == this.voidedAt &&
          other.voidedByDeviceId == this.voidedByDeviceId &&
          other.deviceId == this.deviceId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverSeq == this.serverSeq);
}

class SalesCompanion extends UpdateCompanion<Sale> {
  final Value<String> id;
  final Value<int> soldAt;
  final Value<int> totalCentavos;
  final Value<int?> cashReceivedCentavos;
  final Value<int?> changeCentavos;
  final Value<bool> isVoided;
  final Value<int?> voidedAt;
  final Value<String?> voidedByDeviceId;
  final Value<String> deviceId;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> serverSeq;
  final Value<int> rowid;
  const SalesCompanion({
    this.id = const Value.absent(),
    this.soldAt = const Value.absent(),
    this.totalCentavos = const Value.absent(),
    this.cashReceivedCentavos = const Value.absent(),
    this.changeCentavos = const Value.absent(),
    this.isVoided = const Value.absent(),
    this.voidedAt = const Value.absent(),
    this.voidedByDeviceId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SalesCompanion.insert({
    required String id,
    required int soldAt,
    required int totalCentavos,
    this.cashReceivedCentavos = const Value.absent(),
    this.changeCentavos = const Value.absent(),
    this.isVoided = const Value.absent(),
    this.voidedAt = const Value.absent(),
    this.voidedByDeviceId = const Value.absent(),
    required String deviceId,
    required int createdAt,
    required int updatedAt,
    this.serverSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       soldAt = Value(soldAt),
       totalCentavos = Value(totalCentavos),
       deviceId = Value(deviceId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Sale> custom({
    Expression<String>? id,
    Expression<int>? soldAt,
    Expression<int>? totalCentavos,
    Expression<int>? cashReceivedCentavos,
    Expression<int>? changeCentavos,
    Expression<bool>? isVoided,
    Expression<int>? voidedAt,
    Expression<String>? voidedByDeviceId,
    Expression<String>? deviceId,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? serverSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (soldAt != null) 'sold_at': soldAt,
      if (totalCentavos != null) 'total_centavos': totalCentavos,
      if (cashReceivedCentavos != null)
        'cash_received_centavos': cashReceivedCentavos,
      if (changeCentavos != null) 'change_centavos': changeCentavos,
      if (isVoided != null) 'is_voided': isVoided,
      if (voidedAt != null) 'voided_at': voidedAt,
      if (voidedByDeviceId != null) 'voided_by_device_id': voidedByDeviceId,
      if (deviceId != null) 'device_id': deviceId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SalesCompanion copyWith({
    Value<String>? id,
    Value<int>? soldAt,
    Value<int>? totalCentavos,
    Value<int?>? cashReceivedCentavos,
    Value<int?>? changeCentavos,
    Value<bool>? isVoided,
    Value<int?>? voidedAt,
    Value<String?>? voidedByDeviceId,
    Value<String>? deviceId,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? serverSeq,
    Value<int>? rowid,
  }) {
    return SalesCompanion(
      id: id ?? this.id,
      soldAt: soldAt ?? this.soldAt,
      totalCentavos: totalCentavos ?? this.totalCentavos,
      cashReceivedCentavos: cashReceivedCentavos ?? this.cashReceivedCentavos,
      changeCentavos: changeCentavos ?? this.changeCentavos,
      isVoided: isVoided ?? this.isVoided,
      voidedAt: voidedAt ?? this.voidedAt,
      voidedByDeviceId: voidedByDeviceId ?? this.voidedByDeviceId,
      deviceId: deviceId ?? this.deviceId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverSeq: serverSeq ?? this.serverSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (soldAt.present) {
      map['sold_at'] = Variable<int>(soldAt.value);
    }
    if (totalCentavos.present) {
      map['total_centavos'] = Variable<int>(totalCentavos.value);
    }
    if (cashReceivedCentavos.present) {
      map['cash_received_centavos'] = Variable<int>(cashReceivedCentavos.value);
    }
    if (changeCentavos.present) {
      map['change_centavos'] = Variable<int>(changeCentavos.value);
    }
    if (isVoided.present) {
      map['is_voided'] = Variable<bool>(isVoided.value);
    }
    if (voidedAt.present) {
      map['voided_at'] = Variable<int>(voidedAt.value);
    }
    if (voidedByDeviceId.present) {
      map['voided_by_device_id'] = Variable<String>(voidedByDeviceId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SalesCompanion(')
          ..write('id: $id, ')
          ..write('soldAt: $soldAt, ')
          ..write('totalCentavos: $totalCentavos, ')
          ..write('cashReceivedCentavos: $cashReceivedCentavos, ')
          ..write('changeCentavos: $changeCentavos, ')
          ..write('isVoided: $isVoided, ')
          ..write('voidedAt: $voidedAt, ')
          ..write('voidedByDeviceId: $voidedByDeviceId, ')
          ..write('deviceId: $deviceId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SaleItemsTable extends SaleItems
    with TableInfo<$SaleItemsTable, SaleItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SaleItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  @override
  late final GeneratedColumn<String> saleId = GeneratedColumn<String>(
    'sale_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sales (id)',
    ),
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES items (id)',
    ),
  );
  static const VerificationMeta _itemNameSnapshotMeta = const VerificationMeta(
    'itemNameSnapshot',
  );
  @override
  late final GeneratedColumn<String> itemNameSnapshot = GeneratedColumn<String>(
    'item_name_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdSnapshotMeta =
      const VerificationMeta('categoryIdSnapshot');
  @override
  late final GeneratedColumn<String> categoryIdSnapshot =
      GeneratedColumn<String>(
        'category_id_snapshot',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _unitTypeMeta = const VerificationMeta(
    'unitType',
  );
  @override
  late final GeneratedColumn<String> unitType = GeneratedColumn<String>(
    'unit_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _piecesPerUnitMeta = const VerificationMeta(
    'piecesPerUnit',
  );
  @override
  late final GeneratedColumn<int> piecesPerUnit = GeneratedColumn<int>(
    'pieces_per_unit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitPriceCentavosMeta = const VerificationMeta(
    'unitPriceCentavos',
  );
  @override
  late final GeneratedColumn<int> unitPriceCentavos = GeneratedColumn<int>(
    'unit_price_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitCostCentavosMeta = const VerificationMeta(
    'unitCostCentavos',
  );
  @override
  late final GeneratedColumn<int> unitCostCentavos = GeneratedColumn<int>(
    'unit_cost_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lineTotalCentavosMeta = const VerificationMeta(
    'lineTotalCentavos',
  );
  @override
  late final GeneratedColumn<int> lineTotalCentavos = GeneratedColumn<int>(
    'line_total_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lineCostCentavosMeta = const VerificationMeta(
    'lineCostCentavos',
  );
  @override
  late final GeneratedColumn<int> lineCostCentavos = GeneratedColumn<int>(
    'line_cost_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    saleId,
    itemId,
    itemNameSnapshot,
    categoryIdSnapshot,
    unitType,
    piecesPerUnit,
    quantity,
    unitPriceCentavos,
    unitCostCentavos,
    lineTotalCentavos,
    lineCostCentavos,
    deviceId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sale_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<SaleItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sale_id')) {
      context.handle(
        _saleIdMeta,
        saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_saleIdMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('item_name_snapshot')) {
      context.handle(
        _itemNameSnapshotMeta,
        itemNameSnapshot.isAcceptableOrUnknown(
          data['item_name_snapshot']!,
          _itemNameSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_itemNameSnapshotMeta);
    }
    if (data.containsKey('category_id_snapshot')) {
      context.handle(
        _categoryIdSnapshotMeta,
        categoryIdSnapshot.isAcceptableOrUnknown(
          data['category_id_snapshot']!,
          _categoryIdSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryIdSnapshotMeta);
    }
    if (data.containsKey('unit_type')) {
      context.handle(
        _unitTypeMeta,
        unitType.isAcceptableOrUnknown(data['unit_type']!, _unitTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_unitTypeMeta);
    }
    if (data.containsKey('pieces_per_unit')) {
      context.handle(
        _piecesPerUnitMeta,
        piecesPerUnit.isAcceptableOrUnknown(
          data['pieces_per_unit']!,
          _piecesPerUnitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_piecesPerUnitMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('unit_price_centavos')) {
      context.handle(
        _unitPriceCentavosMeta,
        unitPriceCentavos.isAcceptableOrUnknown(
          data['unit_price_centavos']!,
          _unitPriceCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unitPriceCentavosMeta);
    }
    if (data.containsKey('unit_cost_centavos')) {
      context.handle(
        _unitCostCentavosMeta,
        unitCostCentavos.isAcceptableOrUnknown(
          data['unit_cost_centavos']!,
          _unitCostCentavosMeta,
        ),
      );
    }
    if (data.containsKey('line_total_centavos')) {
      context.handle(
        _lineTotalCentavosMeta,
        lineTotalCentavos.isAcceptableOrUnknown(
          data['line_total_centavos']!,
          _lineTotalCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lineTotalCentavosMeta);
    }
    if (data.containsKey('line_cost_centavos')) {
      context.handle(
        _lineCostCentavosMeta,
        lineCostCentavos.isAcceptableOrUnknown(
          data['line_cost_centavos']!,
          _lineCostCentavosMeta,
        ),
      );
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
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
  SaleItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SaleItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      saleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sale_id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      itemNameSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_name_snapshot'],
      )!,
      categoryIdSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id_snapshot'],
      )!,
      unitType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_type'],
      )!,
      piecesPerUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pieces_per_unit'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      unitPriceCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_price_centavos'],
      )!,
      unitCostCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_cost_centavos'],
      ),
      lineTotalCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line_total_centavos'],
      )!,
      lineCostCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line_cost_centavos'],
      ),
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SaleItemsTable createAlias(String alias) {
    return $SaleItemsTable(attachedDatabase, alias);
  }
}

class SaleItem extends DataClass implements Insertable<SaleItem> {
  final String id;
  final String saleId;
  final String itemId;
  final String itemNameSnapshot;
  final String categoryIdSnapshot;
  final String unitType;
  final int piecesPerUnit;
  final int quantity;
  final int unitPriceCentavos;
  final int? unitCostCentavos;
  final int lineTotalCentavos;
  final int? lineCostCentavos;
  final String deviceId;
  final int createdAt;
  const SaleItem({
    required this.id,
    required this.saleId,
    required this.itemId,
    required this.itemNameSnapshot,
    required this.categoryIdSnapshot,
    required this.unitType,
    required this.piecesPerUnit,
    required this.quantity,
    required this.unitPriceCentavos,
    this.unitCostCentavos,
    required this.lineTotalCentavos,
    this.lineCostCentavos,
    required this.deviceId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sale_id'] = Variable<String>(saleId);
    map['item_id'] = Variable<String>(itemId);
    map['item_name_snapshot'] = Variable<String>(itemNameSnapshot);
    map['category_id_snapshot'] = Variable<String>(categoryIdSnapshot);
    map['unit_type'] = Variable<String>(unitType);
    map['pieces_per_unit'] = Variable<int>(piecesPerUnit);
    map['quantity'] = Variable<int>(quantity);
    map['unit_price_centavos'] = Variable<int>(unitPriceCentavos);
    if (!nullToAbsent || unitCostCentavos != null) {
      map['unit_cost_centavos'] = Variable<int>(unitCostCentavos);
    }
    map['line_total_centavos'] = Variable<int>(lineTotalCentavos);
    if (!nullToAbsent || lineCostCentavos != null) {
      map['line_cost_centavos'] = Variable<int>(lineCostCentavos);
    }
    map['device_id'] = Variable<String>(deviceId);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  SaleItemsCompanion toCompanion(bool nullToAbsent) {
    return SaleItemsCompanion(
      id: Value(id),
      saleId: Value(saleId),
      itemId: Value(itemId),
      itemNameSnapshot: Value(itemNameSnapshot),
      categoryIdSnapshot: Value(categoryIdSnapshot),
      unitType: Value(unitType),
      piecesPerUnit: Value(piecesPerUnit),
      quantity: Value(quantity),
      unitPriceCentavos: Value(unitPriceCentavos),
      unitCostCentavos: unitCostCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(unitCostCentavos),
      lineTotalCentavos: Value(lineTotalCentavos),
      lineCostCentavos: lineCostCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(lineCostCentavos),
      deviceId: Value(deviceId),
      createdAt: Value(createdAt),
    );
  }

  factory SaleItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SaleItem(
      id: serializer.fromJson<String>(json['id']),
      saleId: serializer.fromJson<String>(json['saleId']),
      itemId: serializer.fromJson<String>(json['itemId']),
      itemNameSnapshot: serializer.fromJson<String>(json['itemNameSnapshot']),
      categoryIdSnapshot: serializer.fromJson<String>(
        json['categoryIdSnapshot'],
      ),
      unitType: serializer.fromJson<String>(json['unitType']),
      piecesPerUnit: serializer.fromJson<int>(json['piecesPerUnit']),
      quantity: serializer.fromJson<int>(json['quantity']),
      unitPriceCentavos: serializer.fromJson<int>(json['unitPriceCentavos']),
      unitCostCentavos: serializer.fromJson<int?>(json['unitCostCentavos']),
      lineTotalCentavos: serializer.fromJson<int>(json['lineTotalCentavos']),
      lineCostCentavos: serializer.fromJson<int?>(json['lineCostCentavos']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'saleId': serializer.toJson<String>(saleId),
      'itemId': serializer.toJson<String>(itemId),
      'itemNameSnapshot': serializer.toJson<String>(itemNameSnapshot),
      'categoryIdSnapshot': serializer.toJson<String>(categoryIdSnapshot),
      'unitType': serializer.toJson<String>(unitType),
      'piecesPerUnit': serializer.toJson<int>(piecesPerUnit),
      'quantity': serializer.toJson<int>(quantity),
      'unitPriceCentavos': serializer.toJson<int>(unitPriceCentavos),
      'unitCostCentavos': serializer.toJson<int?>(unitCostCentavos),
      'lineTotalCentavos': serializer.toJson<int>(lineTotalCentavos),
      'lineCostCentavos': serializer.toJson<int?>(lineCostCentavos),
      'deviceId': serializer.toJson<String>(deviceId),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  SaleItem copyWith({
    String? id,
    String? saleId,
    String? itemId,
    String? itemNameSnapshot,
    String? categoryIdSnapshot,
    String? unitType,
    int? piecesPerUnit,
    int? quantity,
    int? unitPriceCentavos,
    Value<int?> unitCostCentavos = const Value.absent(),
    int? lineTotalCentavos,
    Value<int?> lineCostCentavos = const Value.absent(),
    String? deviceId,
    int? createdAt,
  }) => SaleItem(
    id: id ?? this.id,
    saleId: saleId ?? this.saleId,
    itemId: itemId ?? this.itemId,
    itemNameSnapshot: itemNameSnapshot ?? this.itemNameSnapshot,
    categoryIdSnapshot: categoryIdSnapshot ?? this.categoryIdSnapshot,
    unitType: unitType ?? this.unitType,
    piecesPerUnit: piecesPerUnit ?? this.piecesPerUnit,
    quantity: quantity ?? this.quantity,
    unitPriceCentavos: unitPriceCentavos ?? this.unitPriceCentavos,
    unitCostCentavos: unitCostCentavos.present
        ? unitCostCentavos.value
        : this.unitCostCentavos,
    lineTotalCentavos: lineTotalCentavos ?? this.lineTotalCentavos,
    lineCostCentavos: lineCostCentavos.present
        ? lineCostCentavos.value
        : this.lineCostCentavos,
    deviceId: deviceId ?? this.deviceId,
    createdAt: createdAt ?? this.createdAt,
  );
  SaleItem copyWithCompanion(SaleItemsCompanion data) {
    return SaleItem(
      id: data.id.present ? data.id.value : this.id,
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      itemNameSnapshot: data.itemNameSnapshot.present
          ? data.itemNameSnapshot.value
          : this.itemNameSnapshot,
      categoryIdSnapshot: data.categoryIdSnapshot.present
          ? data.categoryIdSnapshot.value
          : this.categoryIdSnapshot,
      unitType: data.unitType.present ? data.unitType.value : this.unitType,
      piecesPerUnit: data.piecesPerUnit.present
          ? data.piecesPerUnit.value
          : this.piecesPerUnit,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unitPriceCentavos: data.unitPriceCentavos.present
          ? data.unitPriceCentavos.value
          : this.unitPriceCentavos,
      unitCostCentavos: data.unitCostCentavos.present
          ? data.unitCostCentavos.value
          : this.unitCostCentavos,
      lineTotalCentavos: data.lineTotalCentavos.present
          ? data.lineTotalCentavos.value
          : this.lineTotalCentavos,
      lineCostCentavos: data.lineCostCentavos.present
          ? data.lineCostCentavos.value
          : this.lineCostCentavos,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SaleItem(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('itemId: $itemId, ')
          ..write('itemNameSnapshot: $itemNameSnapshot, ')
          ..write('categoryIdSnapshot: $categoryIdSnapshot, ')
          ..write('unitType: $unitType, ')
          ..write('piecesPerUnit: $piecesPerUnit, ')
          ..write('quantity: $quantity, ')
          ..write('unitPriceCentavos: $unitPriceCentavos, ')
          ..write('unitCostCentavos: $unitCostCentavos, ')
          ..write('lineTotalCentavos: $lineTotalCentavos, ')
          ..write('lineCostCentavos: $lineCostCentavos, ')
          ..write('deviceId: $deviceId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    saleId,
    itemId,
    itemNameSnapshot,
    categoryIdSnapshot,
    unitType,
    piecesPerUnit,
    quantity,
    unitPriceCentavos,
    unitCostCentavos,
    lineTotalCentavos,
    lineCostCentavos,
    deviceId,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SaleItem &&
          other.id == this.id &&
          other.saleId == this.saleId &&
          other.itemId == this.itemId &&
          other.itemNameSnapshot == this.itemNameSnapshot &&
          other.categoryIdSnapshot == this.categoryIdSnapshot &&
          other.unitType == this.unitType &&
          other.piecesPerUnit == this.piecesPerUnit &&
          other.quantity == this.quantity &&
          other.unitPriceCentavos == this.unitPriceCentavos &&
          other.unitCostCentavos == this.unitCostCentavos &&
          other.lineTotalCentavos == this.lineTotalCentavos &&
          other.lineCostCentavos == this.lineCostCentavos &&
          other.deviceId == this.deviceId &&
          other.createdAt == this.createdAt);
}

class SaleItemsCompanion extends UpdateCompanion<SaleItem> {
  final Value<String> id;
  final Value<String> saleId;
  final Value<String> itemId;
  final Value<String> itemNameSnapshot;
  final Value<String> categoryIdSnapshot;
  final Value<String> unitType;
  final Value<int> piecesPerUnit;
  final Value<int> quantity;
  final Value<int> unitPriceCentavos;
  final Value<int?> unitCostCentavos;
  final Value<int> lineTotalCentavos;
  final Value<int?> lineCostCentavos;
  final Value<String> deviceId;
  final Value<int> createdAt;
  final Value<int> rowid;
  const SaleItemsCompanion({
    this.id = const Value.absent(),
    this.saleId = const Value.absent(),
    this.itemId = const Value.absent(),
    this.itemNameSnapshot = const Value.absent(),
    this.categoryIdSnapshot = const Value.absent(),
    this.unitType = const Value.absent(),
    this.piecesPerUnit = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unitPriceCentavos = const Value.absent(),
    this.unitCostCentavos = const Value.absent(),
    this.lineTotalCentavos = const Value.absent(),
    this.lineCostCentavos = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SaleItemsCompanion.insert({
    required String id,
    required String saleId,
    required String itemId,
    required String itemNameSnapshot,
    required String categoryIdSnapshot,
    required String unitType,
    required int piecesPerUnit,
    required int quantity,
    required int unitPriceCentavos,
    this.unitCostCentavos = const Value.absent(),
    required int lineTotalCentavos,
    this.lineCostCentavos = const Value.absent(),
    required String deviceId,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       saleId = Value(saleId),
       itemId = Value(itemId),
       itemNameSnapshot = Value(itemNameSnapshot),
       categoryIdSnapshot = Value(categoryIdSnapshot),
       unitType = Value(unitType),
       piecesPerUnit = Value(piecesPerUnit),
       quantity = Value(quantity),
       unitPriceCentavos = Value(unitPriceCentavos),
       lineTotalCentavos = Value(lineTotalCentavos),
       deviceId = Value(deviceId),
       createdAt = Value(createdAt);
  static Insertable<SaleItem> custom({
    Expression<String>? id,
    Expression<String>? saleId,
    Expression<String>? itemId,
    Expression<String>? itemNameSnapshot,
    Expression<String>? categoryIdSnapshot,
    Expression<String>? unitType,
    Expression<int>? piecesPerUnit,
    Expression<int>? quantity,
    Expression<int>? unitPriceCentavos,
    Expression<int>? unitCostCentavos,
    Expression<int>? lineTotalCentavos,
    Expression<int>? lineCostCentavos,
    Expression<String>? deviceId,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (saleId != null) 'sale_id': saleId,
      if (itemId != null) 'item_id': itemId,
      if (itemNameSnapshot != null) 'item_name_snapshot': itemNameSnapshot,
      if (categoryIdSnapshot != null)
        'category_id_snapshot': categoryIdSnapshot,
      if (unitType != null) 'unit_type': unitType,
      if (piecesPerUnit != null) 'pieces_per_unit': piecesPerUnit,
      if (quantity != null) 'quantity': quantity,
      if (unitPriceCentavos != null) 'unit_price_centavos': unitPriceCentavos,
      if (unitCostCentavos != null) 'unit_cost_centavos': unitCostCentavos,
      if (lineTotalCentavos != null) 'line_total_centavos': lineTotalCentavos,
      if (lineCostCentavos != null) 'line_cost_centavos': lineCostCentavos,
      if (deviceId != null) 'device_id': deviceId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SaleItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? saleId,
    Value<String>? itemId,
    Value<String>? itemNameSnapshot,
    Value<String>? categoryIdSnapshot,
    Value<String>? unitType,
    Value<int>? piecesPerUnit,
    Value<int>? quantity,
    Value<int>? unitPriceCentavos,
    Value<int?>? unitCostCentavos,
    Value<int>? lineTotalCentavos,
    Value<int?>? lineCostCentavos,
    Value<String>? deviceId,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return SaleItemsCompanion(
      id: id ?? this.id,
      saleId: saleId ?? this.saleId,
      itemId: itemId ?? this.itemId,
      itemNameSnapshot: itemNameSnapshot ?? this.itemNameSnapshot,
      categoryIdSnapshot: categoryIdSnapshot ?? this.categoryIdSnapshot,
      unitType: unitType ?? this.unitType,
      piecesPerUnit: piecesPerUnit ?? this.piecesPerUnit,
      quantity: quantity ?? this.quantity,
      unitPriceCentavos: unitPriceCentavos ?? this.unitPriceCentavos,
      unitCostCentavos: unitCostCentavos ?? this.unitCostCentavos,
      lineTotalCentavos: lineTotalCentavos ?? this.lineTotalCentavos,
      lineCostCentavos: lineCostCentavos ?? this.lineCostCentavos,
      deviceId: deviceId ?? this.deviceId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (saleId.present) {
      map['sale_id'] = Variable<String>(saleId.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (itemNameSnapshot.present) {
      map['item_name_snapshot'] = Variable<String>(itemNameSnapshot.value);
    }
    if (categoryIdSnapshot.present) {
      map['category_id_snapshot'] = Variable<String>(categoryIdSnapshot.value);
    }
    if (unitType.present) {
      map['unit_type'] = Variable<String>(unitType.value);
    }
    if (piecesPerUnit.present) {
      map['pieces_per_unit'] = Variable<int>(piecesPerUnit.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (unitPriceCentavos.present) {
      map['unit_price_centavos'] = Variable<int>(unitPriceCentavos.value);
    }
    if (unitCostCentavos.present) {
      map['unit_cost_centavos'] = Variable<int>(unitCostCentavos.value);
    }
    if (lineTotalCentavos.present) {
      map['line_total_centavos'] = Variable<int>(lineTotalCentavos.value);
    }
    if (lineCostCentavos.present) {
      map['line_cost_centavos'] = Variable<int>(lineCostCentavos.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SaleItemsCompanion(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('itemId: $itemId, ')
          ..write('itemNameSnapshot: $itemNameSnapshot, ')
          ..write('categoryIdSnapshot: $categoryIdSnapshot, ')
          ..write('unitType: $unitType, ')
          ..write('piecesPerUnit: $piecesPerUnit, ')
          ..write('quantity: $quantity, ')
          ..write('unitPriceCentavos: $unitPriceCentavos, ')
          ..write('unitCostCentavos: $unitCostCentavos, ')
          ..write('lineTotalCentavos: $lineTotalCentavos, ')
          ..write('lineCostCentavos: $lineCostCentavos, ')
          ..write('deviceId: $deviceId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StockMovementsTable extends StockMovements
    with TableInfo<$StockMovementsTable, StockMovement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockMovementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES items (id)',
    ),
  );
  static const VerificationMeta _movementTypeMeta = const VerificationMeta(
    'movementType',
  );
  @override
  late final GeneratedColumn<String> movementType = GeneratedColumn<String>(
    'movement_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deltaPiecesMeta = const VerificationMeta(
    'deltaPieces',
  );
  @override
  late final GeneratedColumn<int> deltaPieces = GeneratedColumn<int>(
    'delta_pieces',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  @override
  late final GeneratedColumn<String> saleId = GeneratedColumn<String>(
    'sale_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sales (id)',
    ),
  );
  static const VerificationMeta _saleItemIdMeta = const VerificationMeta(
    'saleItemId',
  );
  @override
  late final GeneratedColumn<String> saleItemId = GeneratedColumn<String>(
    'sale_item_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sale_items (id)',
    ),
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
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverSeqMeta = const VerificationMeta(
    'serverSeq',
  );
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    itemId,
    movementType,
    deltaPieces,
    saleId,
    saleItemId,
    note,
    deviceId,
    createdAt,
    serverSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<StockMovement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('movement_type')) {
      context.handle(
        _movementTypeMeta,
        movementType.isAcceptableOrUnknown(
          data['movement_type']!,
          _movementTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_movementTypeMeta);
    }
    if (data.containsKey('delta_pieces')) {
      context.handle(
        _deltaPiecesMeta,
        deltaPieces.isAcceptableOrUnknown(
          data['delta_pieces']!,
          _deltaPiecesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_deltaPiecesMeta);
    }
    if (data.containsKey('sale_id')) {
      context.handle(
        _saleIdMeta,
        saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta),
      );
    }
    if (data.containsKey('sale_item_id')) {
      context.handle(
        _saleItemIdMeta,
        saleItemId.isAcceptableOrUnknown(
          data['sale_item_id']!,
          _saleItemIdMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('server_seq')) {
      context.handle(
        _serverSeqMeta,
        serverSeq.isAcceptableOrUnknown(data['server_seq']!, _serverSeqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StockMovement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockMovement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      movementType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}movement_type'],
      )!,
      deltaPieces: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}delta_pieces'],
      )!,
      saleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sale_id'],
      ),
      saleItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sale_item_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      )!,
    );
  }

  @override
  $StockMovementsTable createAlias(String alias) {
    return $StockMovementsTable(attachedDatabase, alias);
  }
}

class StockMovement extends DataClass implements Insertable<StockMovement> {
  final String id;
  final String itemId;
  final String movementType;
  final int deltaPieces;
  final String? saleId;
  final String? saleItemId;
  final String? note;
  final String deviceId;
  final int createdAt;
  final int serverSeq;
  const StockMovement({
    required this.id,
    required this.itemId,
    required this.movementType,
    required this.deltaPieces,
    this.saleId,
    this.saleItemId,
    this.note,
    required this.deviceId,
    required this.createdAt,
    required this.serverSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['item_id'] = Variable<String>(itemId);
    map['movement_type'] = Variable<String>(movementType);
    map['delta_pieces'] = Variable<int>(deltaPieces);
    if (!nullToAbsent || saleId != null) {
      map['sale_id'] = Variable<String>(saleId);
    }
    if (!nullToAbsent || saleItemId != null) {
      map['sale_item_id'] = Variable<String>(saleItemId);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['device_id'] = Variable<String>(deviceId);
    map['created_at'] = Variable<int>(createdAt);
    map['server_seq'] = Variable<int>(serverSeq);
    return map;
  }

  StockMovementsCompanion toCompanion(bool nullToAbsent) {
    return StockMovementsCompanion(
      id: Value(id),
      itemId: Value(itemId),
      movementType: Value(movementType),
      deltaPieces: Value(deltaPieces),
      saleId: saleId == null && nullToAbsent
          ? const Value.absent()
          : Value(saleId),
      saleItemId: saleItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(saleItemId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      deviceId: Value(deviceId),
      createdAt: Value(createdAt),
      serverSeq: Value(serverSeq),
    );
  }

  factory StockMovement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockMovement(
      id: serializer.fromJson<String>(json['id']),
      itemId: serializer.fromJson<String>(json['itemId']),
      movementType: serializer.fromJson<String>(json['movementType']),
      deltaPieces: serializer.fromJson<int>(json['deltaPieces']),
      saleId: serializer.fromJson<String?>(json['saleId']),
      saleItemId: serializer.fromJson<String?>(json['saleItemId']),
      note: serializer.fromJson<String?>(json['note']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      serverSeq: serializer.fromJson<int>(json['serverSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'itemId': serializer.toJson<String>(itemId),
      'movementType': serializer.toJson<String>(movementType),
      'deltaPieces': serializer.toJson<int>(deltaPieces),
      'saleId': serializer.toJson<String?>(saleId),
      'saleItemId': serializer.toJson<String?>(saleItemId),
      'note': serializer.toJson<String?>(note),
      'deviceId': serializer.toJson<String>(deviceId),
      'createdAt': serializer.toJson<int>(createdAt),
      'serverSeq': serializer.toJson<int>(serverSeq),
    };
  }

  StockMovement copyWith({
    String? id,
    String? itemId,
    String? movementType,
    int? deltaPieces,
    Value<String?> saleId = const Value.absent(),
    Value<String?> saleItemId = const Value.absent(),
    Value<String?> note = const Value.absent(),
    String? deviceId,
    int? createdAt,
    int? serverSeq,
  }) => StockMovement(
    id: id ?? this.id,
    itemId: itemId ?? this.itemId,
    movementType: movementType ?? this.movementType,
    deltaPieces: deltaPieces ?? this.deltaPieces,
    saleId: saleId.present ? saleId.value : this.saleId,
    saleItemId: saleItemId.present ? saleItemId.value : this.saleItemId,
    note: note.present ? note.value : this.note,
    deviceId: deviceId ?? this.deviceId,
    createdAt: createdAt ?? this.createdAt,
    serverSeq: serverSeq ?? this.serverSeq,
  );
  StockMovement copyWithCompanion(StockMovementsCompanion data) {
    return StockMovement(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      movementType: data.movementType.present
          ? data.movementType.value
          : this.movementType,
      deltaPieces: data.deltaPieces.present
          ? data.deltaPieces.value
          : this.deltaPieces,
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      saleItemId: data.saleItemId.present
          ? data.saleItemId.value
          : this.saleItemId,
      note: data.note.present ? data.note.value : this.note,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockMovement(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('movementType: $movementType, ')
          ..write('deltaPieces: $deltaPieces, ')
          ..write('saleId: $saleId, ')
          ..write('saleItemId: $saleItemId, ')
          ..write('note: $note, ')
          ..write('deviceId: $deviceId, ')
          ..write('createdAt: $createdAt, ')
          ..write('serverSeq: $serverSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    itemId,
    movementType,
    deltaPieces,
    saleId,
    saleItemId,
    note,
    deviceId,
    createdAt,
    serverSeq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockMovement &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.movementType == this.movementType &&
          other.deltaPieces == this.deltaPieces &&
          other.saleId == this.saleId &&
          other.saleItemId == this.saleItemId &&
          other.note == this.note &&
          other.deviceId == this.deviceId &&
          other.createdAt == this.createdAt &&
          other.serverSeq == this.serverSeq);
}

class StockMovementsCompanion extends UpdateCompanion<StockMovement> {
  final Value<String> id;
  final Value<String> itemId;
  final Value<String> movementType;
  final Value<int> deltaPieces;
  final Value<String?> saleId;
  final Value<String?> saleItemId;
  final Value<String?> note;
  final Value<String> deviceId;
  final Value<int> createdAt;
  final Value<int> serverSeq;
  final Value<int> rowid;
  const StockMovementsCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.movementType = const Value.absent(),
    this.deltaPieces = const Value.absent(),
    this.saleId = const Value.absent(),
    this.saleItemId = const Value.absent(),
    this.note = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StockMovementsCompanion.insert({
    required String id,
    required String itemId,
    required String movementType,
    required int deltaPieces,
    this.saleId = const Value.absent(),
    this.saleItemId = const Value.absent(),
    this.note = const Value.absent(),
    required String deviceId,
    required int createdAt,
    this.serverSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       itemId = Value(itemId),
       movementType = Value(movementType),
       deltaPieces = Value(deltaPieces),
       deviceId = Value(deviceId),
       createdAt = Value(createdAt);
  static Insertable<StockMovement> custom({
    Expression<String>? id,
    Expression<String>? itemId,
    Expression<String>? movementType,
    Expression<int>? deltaPieces,
    Expression<String>? saleId,
    Expression<String>? saleItemId,
    Expression<String>? note,
    Expression<String>? deviceId,
    Expression<int>? createdAt,
    Expression<int>? serverSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'item_id': itemId,
      if (movementType != null) 'movement_type': movementType,
      if (deltaPieces != null) 'delta_pieces': deltaPieces,
      if (saleId != null) 'sale_id': saleId,
      if (saleItemId != null) 'sale_item_id': saleItemId,
      if (note != null) 'note': note,
      if (deviceId != null) 'device_id': deviceId,
      if (createdAt != null) 'created_at': createdAt,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StockMovementsCompanion copyWith({
    Value<String>? id,
    Value<String>? itemId,
    Value<String>? movementType,
    Value<int>? deltaPieces,
    Value<String?>? saleId,
    Value<String?>? saleItemId,
    Value<String?>? note,
    Value<String>? deviceId,
    Value<int>? createdAt,
    Value<int>? serverSeq,
    Value<int>? rowid,
  }) {
    return StockMovementsCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      movementType: movementType ?? this.movementType,
      deltaPieces: deltaPieces ?? this.deltaPieces,
      saleId: saleId ?? this.saleId,
      saleItemId: saleItemId ?? this.saleItemId,
      note: note ?? this.note,
      deviceId: deviceId ?? this.deviceId,
      createdAt: createdAt ?? this.createdAt,
      serverSeq: serverSeq ?? this.serverSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (movementType.present) {
      map['movement_type'] = Variable<String>(movementType.value);
    }
    if (deltaPieces.present) {
      map['delta_pieces'] = Variable<int>(deltaPieces.value);
    }
    if (saleId.present) {
      map['sale_id'] = Variable<String>(saleId.value);
    }
    if (saleItemId.present) {
      map['sale_item_id'] = Variable<String>(saleItemId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StockMovementsCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('movementType: $movementType, ')
          ..write('deltaPieces: $deltaPieces, ')
          ..write('saleId: $saleId, ')
          ..write('saleItemId: $saleItemId, ')
          ..write('note: $note, ')
          ..write('deviceId: $deviceId, ')
          ..write('createdAt: $createdAt, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DeviceSettingsTableTable extends DeviceSettingsTable
    with TableInfo<$DeviceSettingsTableTable, DeviceSettingsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeviceSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceNameMeta = const VerificationMeta(
    'deviceName',
  );
  @override
  late final GeneratedColumn<String> deviceName = GeneratedColumn<String>(
    'device_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _identityPublicKeyMeta = const VerificationMeta(
    'identityPublicKey',
  );
  @override
  late final GeneratedColumn<String> identityPublicKey =
      GeneratedColumn<String>(
        'identity_public_key',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _identityPrivateKeyMeta =
      const VerificationMeta('identityPrivateKey');
  @override
  late final GeneratedColumn<String> identityPrivateKey =
      GeneratedColumn<String>(
        'identity_private_key',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _deviceRoleMeta = const VerificationMeta(
    'deviceRole',
  );
  @override
  late final GeneratedColumn<String> deviceRole = GeneratedColumn<String>(
    'device_role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('standalone'),
  );
  static const VerificationMeta _syncEpochIdMeta = const VerificationMeta(
    'syncEpochId',
  );
  @override
  late final GeneratedColumn<String> syncEpochId = GeneratedColumn<String>(
    'sync_epoch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pairedMainDeviceIdMeta =
      const VerificationMeta('pairedMainDeviceId');
  @override
  late final GeneratedColumn<String> pairedMainDeviceId =
      GeneratedColumn<String>(
        'paired_main_device_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _pairedMainPublicKeyMeta =
      const VerificationMeta('pairedMainPublicKey');
  @override
  late final GeneratedColumn<String> pairedMainPublicKey =
      GeneratedColumn<String>(
        'paired_main_public_key',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _pairedMainHostMeta = const VerificationMeta(
    'pairedMainHost',
  );
  @override
  late final GeneratedColumn<String> pairedMainHost = GeneratedColumn<String>(
    'paired_main_host',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pairedMainPortMeta = const VerificationMeta(
    'pairedMainPort',
  );
  @override
  late final GeneratedColumn<int> pairedMainPort = GeneratedColumn<int>(
    'paired_main_port',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSyncedServerSeqMeta =
      const VerificationMeta('lastSyncedServerSeq');
  @override
  late final GeneratedColumn<int> lastSyncedServerSeq = GeneratedColumn<int>(
    'last_synced_server_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _languageCodeMeta = const VerificationMeta(
    'languageCode',
  );
  @override
  late final GeneratedColumn<String> languageCode = GeneratedColumn<String>(
    'language_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _textScaleMeta = const VerificationMeta(
    'textScale',
  );
  @override
  late final GeneratedColumn<double> textScale = GeneratedColumn<double>(
    'text_scale',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _itemViewModeMeta = const VerificationMeta(
    'itemViewMode',
  );
  @override
  late final GeneratedColumn<String> itemViewMode = GeneratedColumn<String>(
    'item_view_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('grid'),
  );
  static const VerificationMeta _itemCardSizeMeta = const VerificationMeta(
    'itemCardSize',
  );
  @override
  late final GeneratedColumn<String> itemCardSize = GeneratedColumn<String>(
    'item_card_size',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('medium'),
  );
  static const VerificationMeta _salePanelSideMeta = const VerificationMeta(
    'salePanelSide',
  );
  @override
  late final GeneratedColumn<String> salePanelSide = GeneratedColumn<String>(
    'sale_panel_side',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('right'),
  );
  static const VerificationMeta _salePanelWidthMeta = const VerificationMeta(
    'salePanelWidth',
  );
  @override
  late final GeneratedColumn<double> salePanelWidth = GeneratedColumn<double>(
    'sale_panel_width',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(360.0),
  );
  static const VerificationMeta _lastBackupAtMeta = const VerificationMeta(
    'lastBackupAt',
  );
  @override
  late final GeneratedColumn<int> lastBackupAt = GeneratedColumn<int>(
    'last_backup_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _backupReminderDaysMeta =
      const VerificationMeta('backupReminderDays');
  @override
  late final GeneratedColumn<int> backupReminderDays = GeneratedColumn<int>(
    'backup_reminder_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(7),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deviceId,
    deviceName,
    identityPublicKey,
    identityPrivateKey,
    deviceRole,
    syncEpochId,
    pairedMainDeviceId,
    pairedMainPublicKey,
    pairedMainHost,
    pairedMainPort,
    lastSyncedServerSeq,
    languageCode,
    textScale,
    itemViewMode,
    itemCardSize,
    salePanelSide,
    salePanelWidth,
    lastBackupAt,
    backupReminderDays,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'device_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeviceSettingsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('device_name')) {
      context.handle(
        _deviceNameMeta,
        deviceName.isAcceptableOrUnknown(data['device_name']!, _deviceNameMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceNameMeta);
    }
    if (data.containsKey('identity_public_key')) {
      context.handle(
        _identityPublicKeyMeta,
        identityPublicKey.isAcceptableOrUnknown(
          data['identity_public_key']!,
          _identityPublicKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_identityPublicKeyMeta);
    }
    if (data.containsKey('identity_private_key')) {
      context.handle(
        _identityPrivateKeyMeta,
        identityPrivateKey.isAcceptableOrUnknown(
          data['identity_private_key']!,
          _identityPrivateKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_identityPrivateKeyMeta);
    }
    if (data.containsKey('device_role')) {
      context.handle(
        _deviceRoleMeta,
        deviceRole.isAcceptableOrUnknown(data['device_role']!, _deviceRoleMeta),
      );
    }
    if (data.containsKey('sync_epoch_id')) {
      context.handle(
        _syncEpochIdMeta,
        syncEpochId.isAcceptableOrUnknown(
          data['sync_epoch_id']!,
          _syncEpochIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_syncEpochIdMeta);
    }
    if (data.containsKey('paired_main_device_id')) {
      context.handle(
        _pairedMainDeviceIdMeta,
        pairedMainDeviceId.isAcceptableOrUnknown(
          data['paired_main_device_id']!,
          _pairedMainDeviceIdMeta,
        ),
      );
    }
    if (data.containsKey('paired_main_public_key')) {
      context.handle(
        _pairedMainPublicKeyMeta,
        pairedMainPublicKey.isAcceptableOrUnknown(
          data['paired_main_public_key']!,
          _pairedMainPublicKeyMeta,
        ),
      );
    }
    if (data.containsKey('paired_main_host')) {
      context.handle(
        _pairedMainHostMeta,
        pairedMainHost.isAcceptableOrUnknown(
          data['paired_main_host']!,
          _pairedMainHostMeta,
        ),
      );
    }
    if (data.containsKey('paired_main_port')) {
      context.handle(
        _pairedMainPortMeta,
        pairedMainPort.isAcceptableOrUnknown(
          data['paired_main_port']!,
          _pairedMainPortMeta,
        ),
      );
    }
    if (data.containsKey('last_synced_server_seq')) {
      context.handle(
        _lastSyncedServerSeqMeta,
        lastSyncedServerSeq.isAcceptableOrUnknown(
          data['last_synced_server_seq']!,
          _lastSyncedServerSeqMeta,
        ),
      );
    }
    if (data.containsKey('language_code')) {
      context.handle(
        _languageCodeMeta,
        languageCode.isAcceptableOrUnknown(
          data['language_code']!,
          _languageCodeMeta,
        ),
      );
    }
    if (data.containsKey('text_scale')) {
      context.handle(
        _textScaleMeta,
        textScale.isAcceptableOrUnknown(data['text_scale']!, _textScaleMeta),
      );
    }
    if (data.containsKey('item_view_mode')) {
      context.handle(
        _itemViewModeMeta,
        itemViewMode.isAcceptableOrUnknown(
          data['item_view_mode']!,
          _itemViewModeMeta,
        ),
      );
    }
    if (data.containsKey('item_card_size')) {
      context.handle(
        _itemCardSizeMeta,
        itemCardSize.isAcceptableOrUnknown(
          data['item_card_size']!,
          _itemCardSizeMeta,
        ),
      );
    }
    if (data.containsKey('sale_panel_side')) {
      context.handle(
        _salePanelSideMeta,
        salePanelSide.isAcceptableOrUnknown(
          data['sale_panel_side']!,
          _salePanelSideMeta,
        ),
      );
    }
    if (data.containsKey('sale_panel_width')) {
      context.handle(
        _salePanelWidthMeta,
        salePanelWidth.isAcceptableOrUnknown(
          data['sale_panel_width']!,
          _salePanelWidthMeta,
        ),
      );
    }
    if (data.containsKey('last_backup_at')) {
      context.handle(
        _lastBackupAtMeta,
        lastBackupAt.isAcceptableOrUnknown(
          data['last_backup_at']!,
          _lastBackupAtMeta,
        ),
      );
    }
    if (data.containsKey('backup_reminder_days')) {
      context.handle(
        _backupReminderDaysMeta,
        backupReminderDays.isAcceptableOrUnknown(
          data['backup_reminder_days']!,
          _backupReminderDaysMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeviceSettingsTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeviceSettingsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      deviceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_name'],
      )!,
      identityPublicKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}identity_public_key'],
      )!,
      identityPrivateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}identity_private_key'],
      )!,
      deviceRole: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_role'],
      )!,
      syncEpochId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_epoch_id'],
      )!,
      pairedMainDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paired_main_device_id'],
      ),
      pairedMainPublicKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paired_main_public_key'],
      ),
      pairedMainHost: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paired_main_host'],
      ),
      pairedMainPort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paired_main_port'],
      ),
      lastSyncedServerSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_synced_server_seq'],
      )!,
      languageCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_code'],
      ),
      textScale: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}text_scale'],
      )!,
      itemViewMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_view_mode'],
      )!,
      itemCardSize: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_card_size'],
      )!,
      salePanelSide: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sale_panel_side'],
      )!,
      salePanelWidth: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sale_panel_width'],
      )!,
      lastBackupAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_backup_at'],
      ),
      backupReminderDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}backup_reminder_days'],
      )!,
    );
  }

  @override
  $DeviceSettingsTableTable createAlias(String alias) {
    return $DeviceSettingsTableTable(attachedDatabase, alias);
  }
}

class DeviceSettingsTableData extends DataClass
    implements Insertable<DeviceSettingsTableData> {
  final int id;
  final String deviceId;
  final String deviceName;
  final String identityPublicKey;
  final String identityPrivateKey;
  final String deviceRole;
  final String syncEpochId;
  final String? pairedMainDeviceId;
  final String? pairedMainPublicKey;
  final String? pairedMainHost;
  final int? pairedMainPort;
  final int lastSyncedServerSeq;
  final String? languageCode;
  final double textScale;
  final String itemViewMode;
  final String itemCardSize;
  final String salePanelSide;
  final double salePanelWidth;
  final int? lastBackupAt;
  final int backupReminderDays;
  const DeviceSettingsTableData({
    required this.id,
    required this.deviceId,
    required this.deviceName,
    required this.identityPublicKey,
    required this.identityPrivateKey,
    required this.deviceRole,
    required this.syncEpochId,
    this.pairedMainDeviceId,
    this.pairedMainPublicKey,
    this.pairedMainHost,
    this.pairedMainPort,
    required this.lastSyncedServerSeq,
    this.languageCode,
    required this.textScale,
    required this.itemViewMode,
    required this.itemCardSize,
    required this.salePanelSide,
    required this.salePanelWidth,
    this.lastBackupAt,
    required this.backupReminderDays,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['device_id'] = Variable<String>(deviceId);
    map['device_name'] = Variable<String>(deviceName);
    map['identity_public_key'] = Variable<String>(identityPublicKey);
    map['identity_private_key'] = Variable<String>(identityPrivateKey);
    map['device_role'] = Variable<String>(deviceRole);
    map['sync_epoch_id'] = Variable<String>(syncEpochId);
    if (!nullToAbsent || pairedMainDeviceId != null) {
      map['paired_main_device_id'] = Variable<String>(pairedMainDeviceId);
    }
    if (!nullToAbsent || pairedMainPublicKey != null) {
      map['paired_main_public_key'] = Variable<String>(pairedMainPublicKey);
    }
    if (!nullToAbsent || pairedMainHost != null) {
      map['paired_main_host'] = Variable<String>(pairedMainHost);
    }
    if (!nullToAbsent || pairedMainPort != null) {
      map['paired_main_port'] = Variable<int>(pairedMainPort);
    }
    map['last_synced_server_seq'] = Variable<int>(lastSyncedServerSeq);
    if (!nullToAbsent || languageCode != null) {
      map['language_code'] = Variable<String>(languageCode);
    }
    map['text_scale'] = Variable<double>(textScale);
    map['item_view_mode'] = Variable<String>(itemViewMode);
    map['item_card_size'] = Variable<String>(itemCardSize);
    map['sale_panel_side'] = Variable<String>(salePanelSide);
    map['sale_panel_width'] = Variable<double>(salePanelWidth);
    if (!nullToAbsent || lastBackupAt != null) {
      map['last_backup_at'] = Variable<int>(lastBackupAt);
    }
    map['backup_reminder_days'] = Variable<int>(backupReminderDays);
    return map;
  }

  DeviceSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return DeviceSettingsTableCompanion(
      id: Value(id),
      deviceId: Value(deviceId),
      deviceName: Value(deviceName),
      identityPublicKey: Value(identityPublicKey),
      identityPrivateKey: Value(identityPrivateKey),
      deviceRole: Value(deviceRole),
      syncEpochId: Value(syncEpochId),
      pairedMainDeviceId: pairedMainDeviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(pairedMainDeviceId),
      pairedMainPublicKey: pairedMainPublicKey == null && nullToAbsent
          ? const Value.absent()
          : Value(pairedMainPublicKey),
      pairedMainHost: pairedMainHost == null && nullToAbsent
          ? const Value.absent()
          : Value(pairedMainHost),
      pairedMainPort: pairedMainPort == null && nullToAbsent
          ? const Value.absent()
          : Value(pairedMainPort),
      lastSyncedServerSeq: Value(lastSyncedServerSeq),
      languageCode: languageCode == null && nullToAbsent
          ? const Value.absent()
          : Value(languageCode),
      textScale: Value(textScale),
      itemViewMode: Value(itemViewMode),
      itemCardSize: Value(itemCardSize),
      salePanelSide: Value(salePanelSide),
      salePanelWidth: Value(salePanelWidth),
      lastBackupAt: lastBackupAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastBackupAt),
      backupReminderDays: Value(backupReminderDays),
    );
  }

  factory DeviceSettingsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeviceSettingsTableData(
      id: serializer.fromJson<int>(json['id']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      deviceName: serializer.fromJson<String>(json['deviceName']),
      identityPublicKey: serializer.fromJson<String>(json['identityPublicKey']),
      identityPrivateKey: serializer.fromJson<String>(
        json['identityPrivateKey'],
      ),
      deviceRole: serializer.fromJson<String>(json['deviceRole']),
      syncEpochId: serializer.fromJson<String>(json['syncEpochId']),
      pairedMainDeviceId: serializer.fromJson<String?>(
        json['pairedMainDeviceId'],
      ),
      pairedMainPublicKey: serializer.fromJson<String?>(
        json['pairedMainPublicKey'],
      ),
      pairedMainHost: serializer.fromJson<String?>(json['pairedMainHost']),
      pairedMainPort: serializer.fromJson<int?>(json['pairedMainPort']),
      lastSyncedServerSeq: serializer.fromJson<int>(
        json['lastSyncedServerSeq'],
      ),
      languageCode: serializer.fromJson<String?>(json['languageCode']),
      textScale: serializer.fromJson<double>(json['textScale']),
      itemViewMode: serializer.fromJson<String>(json['itemViewMode']),
      itemCardSize: serializer.fromJson<String>(json['itemCardSize']),
      salePanelSide: serializer.fromJson<String>(json['salePanelSide']),
      salePanelWidth: serializer.fromJson<double>(json['salePanelWidth']),
      lastBackupAt: serializer.fromJson<int?>(json['lastBackupAt']),
      backupReminderDays: serializer.fromJson<int>(json['backupReminderDays']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'deviceId': serializer.toJson<String>(deviceId),
      'deviceName': serializer.toJson<String>(deviceName),
      'identityPublicKey': serializer.toJson<String>(identityPublicKey),
      'identityPrivateKey': serializer.toJson<String>(identityPrivateKey),
      'deviceRole': serializer.toJson<String>(deviceRole),
      'syncEpochId': serializer.toJson<String>(syncEpochId),
      'pairedMainDeviceId': serializer.toJson<String?>(pairedMainDeviceId),
      'pairedMainPublicKey': serializer.toJson<String?>(pairedMainPublicKey),
      'pairedMainHost': serializer.toJson<String?>(pairedMainHost),
      'pairedMainPort': serializer.toJson<int?>(pairedMainPort),
      'lastSyncedServerSeq': serializer.toJson<int>(lastSyncedServerSeq),
      'languageCode': serializer.toJson<String?>(languageCode),
      'textScale': serializer.toJson<double>(textScale),
      'itemViewMode': serializer.toJson<String>(itemViewMode),
      'itemCardSize': serializer.toJson<String>(itemCardSize),
      'salePanelSide': serializer.toJson<String>(salePanelSide),
      'salePanelWidth': serializer.toJson<double>(salePanelWidth),
      'lastBackupAt': serializer.toJson<int?>(lastBackupAt),
      'backupReminderDays': serializer.toJson<int>(backupReminderDays),
    };
  }

  DeviceSettingsTableData copyWith({
    int? id,
    String? deviceId,
    String? deviceName,
    String? identityPublicKey,
    String? identityPrivateKey,
    String? deviceRole,
    String? syncEpochId,
    Value<String?> pairedMainDeviceId = const Value.absent(),
    Value<String?> pairedMainPublicKey = const Value.absent(),
    Value<String?> pairedMainHost = const Value.absent(),
    Value<int?> pairedMainPort = const Value.absent(),
    int? lastSyncedServerSeq,
    Value<String?> languageCode = const Value.absent(),
    double? textScale,
    String? itemViewMode,
    String? itemCardSize,
    String? salePanelSide,
    double? salePanelWidth,
    Value<int?> lastBackupAt = const Value.absent(),
    int? backupReminderDays,
  }) => DeviceSettingsTableData(
    id: id ?? this.id,
    deviceId: deviceId ?? this.deviceId,
    deviceName: deviceName ?? this.deviceName,
    identityPublicKey: identityPublicKey ?? this.identityPublicKey,
    identityPrivateKey: identityPrivateKey ?? this.identityPrivateKey,
    deviceRole: deviceRole ?? this.deviceRole,
    syncEpochId: syncEpochId ?? this.syncEpochId,
    pairedMainDeviceId: pairedMainDeviceId.present
        ? pairedMainDeviceId.value
        : this.pairedMainDeviceId,
    pairedMainPublicKey: pairedMainPublicKey.present
        ? pairedMainPublicKey.value
        : this.pairedMainPublicKey,
    pairedMainHost: pairedMainHost.present
        ? pairedMainHost.value
        : this.pairedMainHost,
    pairedMainPort: pairedMainPort.present
        ? pairedMainPort.value
        : this.pairedMainPort,
    lastSyncedServerSeq: lastSyncedServerSeq ?? this.lastSyncedServerSeq,
    languageCode: languageCode.present ? languageCode.value : this.languageCode,
    textScale: textScale ?? this.textScale,
    itemViewMode: itemViewMode ?? this.itemViewMode,
    itemCardSize: itemCardSize ?? this.itemCardSize,
    salePanelSide: salePanelSide ?? this.salePanelSide,
    salePanelWidth: salePanelWidth ?? this.salePanelWidth,
    lastBackupAt: lastBackupAt.present ? lastBackupAt.value : this.lastBackupAt,
    backupReminderDays: backupReminderDays ?? this.backupReminderDays,
  );
  DeviceSettingsTableData copyWithCompanion(DeviceSettingsTableCompanion data) {
    return DeviceSettingsTableData(
      id: data.id.present ? data.id.value : this.id,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      deviceName: data.deviceName.present
          ? data.deviceName.value
          : this.deviceName,
      identityPublicKey: data.identityPublicKey.present
          ? data.identityPublicKey.value
          : this.identityPublicKey,
      identityPrivateKey: data.identityPrivateKey.present
          ? data.identityPrivateKey.value
          : this.identityPrivateKey,
      deviceRole: data.deviceRole.present
          ? data.deviceRole.value
          : this.deviceRole,
      syncEpochId: data.syncEpochId.present
          ? data.syncEpochId.value
          : this.syncEpochId,
      pairedMainDeviceId: data.pairedMainDeviceId.present
          ? data.pairedMainDeviceId.value
          : this.pairedMainDeviceId,
      pairedMainPublicKey: data.pairedMainPublicKey.present
          ? data.pairedMainPublicKey.value
          : this.pairedMainPublicKey,
      pairedMainHost: data.pairedMainHost.present
          ? data.pairedMainHost.value
          : this.pairedMainHost,
      pairedMainPort: data.pairedMainPort.present
          ? data.pairedMainPort.value
          : this.pairedMainPort,
      lastSyncedServerSeq: data.lastSyncedServerSeq.present
          ? data.lastSyncedServerSeq.value
          : this.lastSyncedServerSeq,
      languageCode: data.languageCode.present
          ? data.languageCode.value
          : this.languageCode,
      textScale: data.textScale.present ? data.textScale.value : this.textScale,
      itemViewMode: data.itemViewMode.present
          ? data.itemViewMode.value
          : this.itemViewMode,
      itemCardSize: data.itemCardSize.present
          ? data.itemCardSize.value
          : this.itemCardSize,
      salePanelSide: data.salePanelSide.present
          ? data.salePanelSide.value
          : this.salePanelSide,
      salePanelWidth: data.salePanelWidth.present
          ? data.salePanelWidth.value
          : this.salePanelWidth,
      lastBackupAt: data.lastBackupAt.present
          ? data.lastBackupAt.value
          : this.lastBackupAt,
      backupReminderDays: data.backupReminderDays.present
          ? data.backupReminderDays.value
          : this.backupReminderDays,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeviceSettingsTableData(')
          ..write('id: $id, ')
          ..write('deviceId: $deviceId, ')
          ..write('deviceName: $deviceName, ')
          ..write('identityPublicKey: $identityPublicKey, ')
          ..write('identityPrivateKey: $identityPrivateKey, ')
          ..write('deviceRole: $deviceRole, ')
          ..write('syncEpochId: $syncEpochId, ')
          ..write('pairedMainDeviceId: $pairedMainDeviceId, ')
          ..write('pairedMainPublicKey: $pairedMainPublicKey, ')
          ..write('pairedMainHost: $pairedMainHost, ')
          ..write('pairedMainPort: $pairedMainPort, ')
          ..write('lastSyncedServerSeq: $lastSyncedServerSeq, ')
          ..write('languageCode: $languageCode, ')
          ..write('textScale: $textScale, ')
          ..write('itemViewMode: $itemViewMode, ')
          ..write('itemCardSize: $itemCardSize, ')
          ..write('salePanelSide: $salePanelSide, ')
          ..write('salePanelWidth: $salePanelWidth, ')
          ..write('lastBackupAt: $lastBackupAt, ')
          ..write('backupReminderDays: $backupReminderDays')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deviceId,
    deviceName,
    identityPublicKey,
    identityPrivateKey,
    deviceRole,
    syncEpochId,
    pairedMainDeviceId,
    pairedMainPublicKey,
    pairedMainHost,
    pairedMainPort,
    lastSyncedServerSeq,
    languageCode,
    textScale,
    itemViewMode,
    itemCardSize,
    salePanelSide,
    salePanelWidth,
    lastBackupAt,
    backupReminderDays,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeviceSettingsTableData &&
          other.id == this.id &&
          other.deviceId == this.deviceId &&
          other.deviceName == this.deviceName &&
          other.identityPublicKey == this.identityPublicKey &&
          other.identityPrivateKey == this.identityPrivateKey &&
          other.deviceRole == this.deviceRole &&
          other.syncEpochId == this.syncEpochId &&
          other.pairedMainDeviceId == this.pairedMainDeviceId &&
          other.pairedMainPublicKey == this.pairedMainPublicKey &&
          other.pairedMainHost == this.pairedMainHost &&
          other.pairedMainPort == this.pairedMainPort &&
          other.lastSyncedServerSeq == this.lastSyncedServerSeq &&
          other.languageCode == this.languageCode &&
          other.textScale == this.textScale &&
          other.itemViewMode == this.itemViewMode &&
          other.itemCardSize == this.itemCardSize &&
          other.salePanelSide == this.salePanelSide &&
          other.salePanelWidth == this.salePanelWidth &&
          other.lastBackupAt == this.lastBackupAt &&
          other.backupReminderDays == this.backupReminderDays);
}

class DeviceSettingsTableCompanion
    extends UpdateCompanion<DeviceSettingsTableData> {
  final Value<int> id;
  final Value<String> deviceId;
  final Value<String> deviceName;
  final Value<String> identityPublicKey;
  final Value<String> identityPrivateKey;
  final Value<String> deviceRole;
  final Value<String> syncEpochId;
  final Value<String?> pairedMainDeviceId;
  final Value<String?> pairedMainPublicKey;
  final Value<String?> pairedMainHost;
  final Value<int?> pairedMainPort;
  final Value<int> lastSyncedServerSeq;
  final Value<String?> languageCode;
  final Value<double> textScale;
  final Value<String> itemViewMode;
  final Value<String> itemCardSize;
  final Value<String> salePanelSide;
  final Value<double> salePanelWidth;
  final Value<int?> lastBackupAt;
  final Value<int> backupReminderDays;
  const DeviceSettingsTableCompanion({
    this.id = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.deviceName = const Value.absent(),
    this.identityPublicKey = const Value.absent(),
    this.identityPrivateKey = const Value.absent(),
    this.deviceRole = const Value.absent(),
    this.syncEpochId = const Value.absent(),
    this.pairedMainDeviceId = const Value.absent(),
    this.pairedMainPublicKey = const Value.absent(),
    this.pairedMainHost = const Value.absent(),
    this.pairedMainPort = const Value.absent(),
    this.lastSyncedServerSeq = const Value.absent(),
    this.languageCode = const Value.absent(),
    this.textScale = const Value.absent(),
    this.itemViewMode = const Value.absent(),
    this.itemCardSize = const Value.absent(),
    this.salePanelSide = const Value.absent(),
    this.salePanelWidth = const Value.absent(),
    this.lastBackupAt = const Value.absent(),
    this.backupReminderDays = const Value.absent(),
  });
  DeviceSettingsTableCompanion.insert({
    this.id = const Value.absent(),
    required String deviceId,
    required String deviceName,
    required String identityPublicKey,
    required String identityPrivateKey,
    this.deviceRole = const Value.absent(),
    required String syncEpochId,
    this.pairedMainDeviceId = const Value.absent(),
    this.pairedMainPublicKey = const Value.absent(),
    this.pairedMainHost = const Value.absent(),
    this.pairedMainPort = const Value.absent(),
    this.lastSyncedServerSeq = const Value.absent(),
    this.languageCode = const Value.absent(),
    this.textScale = const Value.absent(),
    this.itemViewMode = const Value.absent(),
    this.itemCardSize = const Value.absent(),
    this.salePanelSide = const Value.absent(),
    this.salePanelWidth = const Value.absent(),
    this.lastBackupAt = const Value.absent(),
    this.backupReminderDays = const Value.absent(),
  }) : deviceId = Value(deviceId),
       deviceName = Value(deviceName),
       identityPublicKey = Value(identityPublicKey),
       identityPrivateKey = Value(identityPrivateKey),
       syncEpochId = Value(syncEpochId);
  static Insertable<DeviceSettingsTableData> custom({
    Expression<int>? id,
    Expression<String>? deviceId,
    Expression<String>? deviceName,
    Expression<String>? identityPublicKey,
    Expression<String>? identityPrivateKey,
    Expression<String>? deviceRole,
    Expression<String>? syncEpochId,
    Expression<String>? pairedMainDeviceId,
    Expression<String>? pairedMainPublicKey,
    Expression<String>? pairedMainHost,
    Expression<int>? pairedMainPort,
    Expression<int>? lastSyncedServerSeq,
    Expression<String>? languageCode,
    Expression<double>? textScale,
    Expression<String>? itemViewMode,
    Expression<String>? itemCardSize,
    Expression<String>? salePanelSide,
    Expression<double>? salePanelWidth,
    Expression<int>? lastBackupAt,
    Expression<int>? backupReminderDays,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deviceId != null) 'device_id': deviceId,
      if (deviceName != null) 'device_name': deviceName,
      if (identityPublicKey != null) 'identity_public_key': identityPublicKey,
      if (identityPrivateKey != null)
        'identity_private_key': identityPrivateKey,
      if (deviceRole != null) 'device_role': deviceRole,
      if (syncEpochId != null) 'sync_epoch_id': syncEpochId,
      if (pairedMainDeviceId != null)
        'paired_main_device_id': pairedMainDeviceId,
      if (pairedMainPublicKey != null)
        'paired_main_public_key': pairedMainPublicKey,
      if (pairedMainHost != null) 'paired_main_host': pairedMainHost,
      if (pairedMainPort != null) 'paired_main_port': pairedMainPort,
      if (lastSyncedServerSeq != null)
        'last_synced_server_seq': lastSyncedServerSeq,
      if (languageCode != null) 'language_code': languageCode,
      if (textScale != null) 'text_scale': textScale,
      if (itemViewMode != null) 'item_view_mode': itemViewMode,
      if (itemCardSize != null) 'item_card_size': itemCardSize,
      if (salePanelSide != null) 'sale_panel_side': salePanelSide,
      if (salePanelWidth != null) 'sale_panel_width': salePanelWidth,
      if (lastBackupAt != null) 'last_backup_at': lastBackupAt,
      if (backupReminderDays != null)
        'backup_reminder_days': backupReminderDays,
    });
  }

  DeviceSettingsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? deviceId,
    Value<String>? deviceName,
    Value<String>? identityPublicKey,
    Value<String>? identityPrivateKey,
    Value<String>? deviceRole,
    Value<String>? syncEpochId,
    Value<String?>? pairedMainDeviceId,
    Value<String?>? pairedMainPublicKey,
    Value<String?>? pairedMainHost,
    Value<int?>? pairedMainPort,
    Value<int>? lastSyncedServerSeq,
    Value<String?>? languageCode,
    Value<double>? textScale,
    Value<String>? itemViewMode,
    Value<String>? itemCardSize,
    Value<String>? salePanelSide,
    Value<double>? salePanelWidth,
    Value<int?>? lastBackupAt,
    Value<int>? backupReminderDays,
  }) {
    return DeviceSettingsTableCompanion(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      deviceName: deviceName ?? this.deviceName,
      identityPublicKey: identityPublicKey ?? this.identityPublicKey,
      identityPrivateKey: identityPrivateKey ?? this.identityPrivateKey,
      deviceRole: deviceRole ?? this.deviceRole,
      syncEpochId: syncEpochId ?? this.syncEpochId,
      pairedMainDeviceId: pairedMainDeviceId ?? this.pairedMainDeviceId,
      pairedMainPublicKey: pairedMainPublicKey ?? this.pairedMainPublicKey,
      pairedMainHost: pairedMainHost ?? this.pairedMainHost,
      pairedMainPort: pairedMainPort ?? this.pairedMainPort,
      lastSyncedServerSeq: lastSyncedServerSeq ?? this.lastSyncedServerSeq,
      languageCode: languageCode ?? this.languageCode,
      textScale: textScale ?? this.textScale,
      itemViewMode: itemViewMode ?? this.itemViewMode,
      itemCardSize: itemCardSize ?? this.itemCardSize,
      salePanelSide: salePanelSide ?? this.salePanelSide,
      salePanelWidth: salePanelWidth ?? this.salePanelWidth,
      lastBackupAt: lastBackupAt ?? this.lastBackupAt,
      backupReminderDays: backupReminderDays ?? this.backupReminderDays,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (deviceName.present) {
      map['device_name'] = Variable<String>(deviceName.value);
    }
    if (identityPublicKey.present) {
      map['identity_public_key'] = Variable<String>(identityPublicKey.value);
    }
    if (identityPrivateKey.present) {
      map['identity_private_key'] = Variable<String>(identityPrivateKey.value);
    }
    if (deviceRole.present) {
      map['device_role'] = Variable<String>(deviceRole.value);
    }
    if (syncEpochId.present) {
      map['sync_epoch_id'] = Variable<String>(syncEpochId.value);
    }
    if (pairedMainDeviceId.present) {
      map['paired_main_device_id'] = Variable<String>(pairedMainDeviceId.value);
    }
    if (pairedMainPublicKey.present) {
      map['paired_main_public_key'] = Variable<String>(
        pairedMainPublicKey.value,
      );
    }
    if (pairedMainHost.present) {
      map['paired_main_host'] = Variable<String>(pairedMainHost.value);
    }
    if (pairedMainPort.present) {
      map['paired_main_port'] = Variable<int>(pairedMainPort.value);
    }
    if (lastSyncedServerSeq.present) {
      map['last_synced_server_seq'] = Variable<int>(lastSyncedServerSeq.value);
    }
    if (languageCode.present) {
      map['language_code'] = Variable<String>(languageCode.value);
    }
    if (textScale.present) {
      map['text_scale'] = Variable<double>(textScale.value);
    }
    if (itemViewMode.present) {
      map['item_view_mode'] = Variable<String>(itemViewMode.value);
    }
    if (itemCardSize.present) {
      map['item_card_size'] = Variable<String>(itemCardSize.value);
    }
    if (salePanelSide.present) {
      map['sale_panel_side'] = Variable<String>(salePanelSide.value);
    }
    if (salePanelWidth.present) {
      map['sale_panel_width'] = Variable<double>(salePanelWidth.value);
    }
    if (lastBackupAt.present) {
      map['last_backup_at'] = Variable<int>(lastBackupAt.value);
    }
    if (backupReminderDays.present) {
      map['backup_reminder_days'] = Variable<int>(backupReminderDays.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeviceSettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('deviceId: $deviceId, ')
          ..write('deviceName: $deviceName, ')
          ..write('identityPublicKey: $identityPublicKey, ')
          ..write('identityPrivateKey: $identityPrivateKey, ')
          ..write('deviceRole: $deviceRole, ')
          ..write('syncEpochId: $syncEpochId, ')
          ..write('pairedMainDeviceId: $pairedMainDeviceId, ')
          ..write('pairedMainPublicKey: $pairedMainPublicKey, ')
          ..write('pairedMainHost: $pairedMainHost, ')
          ..write('pairedMainPort: $pairedMainPort, ')
          ..write('lastSyncedServerSeq: $lastSyncedServerSeq, ')
          ..write('languageCode: $languageCode, ')
          ..write('textScale: $textScale, ')
          ..write('itemViewMode: $itemViewMode, ')
          ..write('itemCardSize: $itemCardSize, ')
          ..write('salePanelSide: $salePanelSide, ')
          ..write('salePanelWidth: $salePanelWidth, ')
          ..write('lastBackupAt: $lastBackupAt, ')
          ..write('backupReminderDays: $backupReminderDays')
          ..write(')'))
        .toString();
  }
}

class $PairedDevicesTable extends PairedDevices
    with TableInfo<$PairedDevicesTable, PairedDevice> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PairedDevicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceNameMeta = const VerificationMeta(
    'deviceName',
  );
  @override
  late final GeneratedColumn<String> deviceName = GeneratedColumn<String>(
    'device_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _publicKeyMeta = const VerificationMeta(
    'publicKey',
  );
  @override
  late final GeneratedColumn<String> publicKey = GeneratedColumn<String>(
    'public_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _approvedAtMeta = const VerificationMeta(
    'approvedAt',
  );
  @override
  late final GeneratedColumn<int> approvedAt = GeneratedColumn<int>(
    'approved_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSeenAtMeta = const VerificationMeta(
    'lastSeenAt',
  );
  @override
  late final GeneratedColumn<int> lastSeenAt = GeneratedColumn<int>(
    'last_seen_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    deviceId,
    deviceName,
    publicKey,
    status,
    approvedAt,
    lastSeenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'paired_devices';
  @override
  VerificationContext validateIntegrity(
    Insertable<PairedDevice> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('device_name')) {
      context.handle(
        _deviceNameMeta,
        deviceName.isAcceptableOrUnknown(data['device_name']!, _deviceNameMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceNameMeta);
    }
    if (data.containsKey('public_key')) {
      context.handle(
        _publicKeyMeta,
        publicKey.isAcceptableOrUnknown(data['public_key']!, _publicKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_publicKeyMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('approved_at')) {
      context.handle(
        _approvedAtMeta,
        approvedAt.isAcceptableOrUnknown(data['approved_at']!, _approvedAtMeta),
      );
    }
    if (data.containsKey('last_seen_at')) {
      context.handle(
        _lastSeenAtMeta,
        lastSeenAt.isAcceptableOrUnknown(
          data['last_seen_at']!,
          _lastSeenAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {deviceId};
  @override
  PairedDevice map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PairedDevice(
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      deviceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_name'],
      )!,
      publicKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}public_key'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      approvedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}approved_at'],
      ),
      lastSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_seen_at'],
      ),
    );
  }

  @override
  $PairedDevicesTable createAlias(String alias) {
    return $PairedDevicesTable(attachedDatabase, alias);
  }
}

class PairedDevice extends DataClass implements Insertable<PairedDevice> {
  final String deviceId;
  final String deviceName;
  final String publicKey;
  final String status;
  final int? approvedAt;
  final int? lastSeenAt;
  const PairedDevice({
    required this.deviceId,
    required this.deviceName,
    required this.publicKey,
    required this.status,
    this.approvedAt,
    this.lastSeenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['device_id'] = Variable<String>(deviceId);
    map['device_name'] = Variable<String>(deviceName);
    map['public_key'] = Variable<String>(publicKey);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || approvedAt != null) {
      map['approved_at'] = Variable<int>(approvedAt);
    }
    if (!nullToAbsent || lastSeenAt != null) {
      map['last_seen_at'] = Variable<int>(lastSeenAt);
    }
    return map;
  }

  PairedDevicesCompanion toCompanion(bool nullToAbsent) {
    return PairedDevicesCompanion(
      deviceId: Value(deviceId),
      deviceName: Value(deviceName),
      publicKey: Value(publicKey),
      status: Value(status),
      approvedAt: approvedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(approvedAt),
      lastSeenAt: lastSeenAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSeenAt),
    );
  }

  factory PairedDevice.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PairedDevice(
      deviceId: serializer.fromJson<String>(json['deviceId']),
      deviceName: serializer.fromJson<String>(json['deviceName']),
      publicKey: serializer.fromJson<String>(json['publicKey']),
      status: serializer.fromJson<String>(json['status']),
      approvedAt: serializer.fromJson<int?>(json['approvedAt']),
      lastSeenAt: serializer.fromJson<int?>(json['lastSeenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'deviceId': serializer.toJson<String>(deviceId),
      'deviceName': serializer.toJson<String>(deviceName),
      'publicKey': serializer.toJson<String>(publicKey),
      'status': serializer.toJson<String>(status),
      'approvedAt': serializer.toJson<int?>(approvedAt),
      'lastSeenAt': serializer.toJson<int?>(lastSeenAt),
    };
  }

  PairedDevice copyWith({
    String? deviceId,
    String? deviceName,
    String? publicKey,
    String? status,
    Value<int?> approvedAt = const Value.absent(),
    Value<int?> lastSeenAt = const Value.absent(),
  }) => PairedDevice(
    deviceId: deviceId ?? this.deviceId,
    deviceName: deviceName ?? this.deviceName,
    publicKey: publicKey ?? this.publicKey,
    status: status ?? this.status,
    approvedAt: approvedAt.present ? approvedAt.value : this.approvedAt,
    lastSeenAt: lastSeenAt.present ? lastSeenAt.value : this.lastSeenAt,
  );
  PairedDevice copyWithCompanion(PairedDevicesCompanion data) {
    return PairedDevice(
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      deviceName: data.deviceName.present
          ? data.deviceName.value
          : this.deviceName,
      publicKey: data.publicKey.present ? data.publicKey.value : this.publicKey,
      status: data.status.present ? data.status.value : this.status,
      approvedAt: data.approvedAt.present
          ? data.approvedAt.value
          : this.approvedAt,
      lastSeenAt: data.lastSeenAt.present
          ? data.lastSeenAt.value
          : this.lastSeenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PairedDevice(')
          ..write('deviceId: $deviceId, ')
          ..write('deviceName: $deviceName, ')
          ..write('publicKey: $publicKey, ')
          ..write('status: $status, ')
          ..write('approvedAt: $approvedAt, ')
          ..write('lastSeenAt: $lastSeenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    deviceId,
    deviceName,
    publicKey,
    status,
    approvedAt,
    lastSeenAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PairedDevice &&
          other.deviceId == this.deviceId &&
          other.deviceName == this.deviceName &&
          other.publicKey == this.publicKey &&
          other.status == this.status &&
          other.approvedAt == this.approvedAt &&
          other.lastSeenAt == this.lastSeenAt);
}

class PairedDevicesCompanion extends UpdateCompanion<PairedDevice> {
  final Value<String> deviceId;
  final Value<String> deviceName;
  final Value<String> publicKey;
  final Value<String> status;
  final Value<int?> approvedAt;
  final Value<int?> lastSeenAt;
  final Value<int> rowid;
  const PairedDevicesCompanion({
    this.deviceId = const Value.absent(),
    this.deviceName = const Value.absent(),
    this.publicKey = const Value.absent(),
    this.status = const Value.absent(),
    this.approvedAt = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PairedDevicesCompanion.insert({
    required String deviceId,
    required String deviceName,
    required String publicKey,
    required String status,
    this.approvedAt = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : deviceId = Value(deviceId),
       deviceName = Value(deviceName),
       publicKey = Value(publicKey),
       status = Value(status);
  static Insertable<PairedDevice> custom({
    Expression<String>? deviceId,
    Expression<String>? deviceName,
    Expression<String>? publicKey,
    Expression<String>? status,
    Expression<int>? approvedAt,
    Expression<int>? lastSeenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (deviceId != null) 'device_id': deviceId,
      if (deviceName != null) 'device_name': deviceName,
      if (publicKey != null) 'public_key': publicKey,
      if (status != null) 'status': status,
      if (approvedAt != null) 'approved_at': approvedAt,
      if (lastSeenAt != null) 'last_seen_at': lastSeenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PairedDevicesCompanion copyWith({
    Value<String>? deviceId,
    Value<String>? deviceName,
    Value<String>? publicKey,
    Value<String>? status,
    Value<int?>? approvedAt,
    Value<int?>? lastSeenAt,
    Value<int>? rowid,
  }) {
    return PairedDevicesCompanion(
      deviceId: deviceId ?? this.deviceId,
      deviceName: deviceName ?? this.deviceName,
      publicKey: publicKey ?? this.publicKey,
      status: status ?? this.status,
      approvedAt: approvedAt ?? this.approvedAt,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (deviceName.present) {
      map['device_name'] = Variable<String>(deviceName.value);
    }
    if (publicKey.present) {
      map['public_key'] = Variable<String>(publicKey.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (approvedAt.present) {
      map['approved_at'] = Variable<int>(approvedAt.value);
    }
    if (lastSeenAt.present) {
      map['last_seen_at'] = Variable<int>(lastSeenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PairedDevicesCompanion(')
          ..write('deviceId: $deviceId, ')
          ..write('deviceName: $deviceName, ')
          ..write('publicKey: $publicKey, ')
          ..write('status: $status, ')
          ..write('approvedAt: $approvedAt, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncEventsTable extends SyncEvents
    with TableInfo<$SyncEventsTable, SyncEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _serverSeqMeta = const VerificationMeta(
    'serverSeq',
  );
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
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
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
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
  static const VerificationMeta _originDeviceIdMeta = const VerificationMeta(
    'originDeviceId',
  );
  @override
  late final GeneratedColumn<String> originDeviceId = GeneratedColumn<String>(
    'origin_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    serverSeq,
    eventId,
    entityType,
    entityId,
    payloadJson,
    originDeviceId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('server_seq')) {
      context.handle(
        _serverSeqMeta,
        serverSeq.isAcceptableOrUnknown(data['server_seq']!, _serverSeqMeta),
      );
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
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
    if (data.containsKey('origin_device_id')) {
      context.handle(
        _originDeviceIdMeta,
        originDeviceId.isAcceptableOrUnknown(
          data['origin_device_id']!,
          _originDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originDeviceIdMeta);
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
  Set<GeneratedColumn> get $primaryKey => {serverSeq};
  @override
  SyncEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncEvent(
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      originDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_device_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SyncEventsTable createAlias(String alias) {
    return $SyncEventsTable(attachedDatabase, alias);
  }
}

class SyncEvent extends DataClass implements Insertable<SyncEvent> {
  final int serverSeq;
  final String eventId;
  final String entityType;
  final String entityId;
  final String payloadJson;
  final String originDeviceId;
  final int createdAt;
  const SyncEvent({
    required this.serverSeq,
    required this.eventId,
    required this.entityType,
    required this.entityId,
    required this.payloadJson,
    required this.originDeviceId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['server_seq'] = Variable<int>(serverSeq);
    map['event_id'] = Variable<String>(eventId);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['payload_json'] = Variable<String>(payloadJson);
    map['origin_device_id'] = Variable<String>(originDeviceId);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  SyncEventsCompanion toCompanion(bool nullToAbsent) {
    return SyncEventsCompanion(
      serverSeq: Value(serverSeq),
      eventId: Value(eventId),
      entityType: Value(entityType),
      entityId: Value(entityId),
      payloadJson: Value(payloadJson),
      originDeviceId: Value(originDeviceId),
      createdAt: Value(createdAt),
    );
  }

  factory SyncEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncEvent(
      serverSeq: serializer.fromJson<int>(json['serverSeq']),
      eventId: serializer.fromJson<String>(json['eventId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      originDeviceId: serializer.fromJson<String>(json['originDeviceId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'serverSeq': serializer.toJson<int>(serverSeq),
      'eventId': serializer.toJson<String>(eventId),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'originDeviceId': serializer.toJson<String>(originDeviceId),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  SyncEvent copyWith({
    int? serverSeq,
    String? eventId,
    String? entityType,
    String? entityId,
    String? payloadJson,
    String? originDeviceId,
    int? createdAt,
  }) => SyncEvent(
    serverSeq: serverSeq ?? this.serverSeq,
    eventId: eventId ?? this.eventId,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    payloadJson: payloadJson ?? this.payloadJson,
    originDeviceId: originDeviceId ?? this.originDeviceId,
    createdAt: createdAt ?? this.createdAt,
  );
  SyncEvent copyWithCompanion(SyncEventsCompanion data) {
    return SyncEvent(
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      originDeviceId: data.originDeviceId.present
          ? data.originDeviceId.value
          : this.originDeviceId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncEvent(')
          ..write('serverSeq: $serverSeq, ')
          ..write('eventId: $eventId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('originDeviceId: $originDeviceId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    serverSeq,
    eventId,
    entityType,
    entityId,
    payloadJson,
    originDeviceId,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncEvent &&
          other.serverSeq == this.serverSeq &&
          other.eventId == this.eventId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.payloadJson == this.payloadJson &&
          other.originDeviceId == this.originDeviceId &&
          other.createdAt == this.createdAt);
}

class SyncEventsCompanion extends UpdateCompanion<SyncEvent> {
  final Value<int> serverSeq;
  final Value<String> eventId;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> payloadJson;
  final Value<String> originDeviceId;
  final Value<int> createdAt;
  const SyncEventsCompanion({
    this.serverSeq = const Value.absent(),
    this.eventId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.originDeviceId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SyncEventsCompanion.insert({
    this.serverSeq = const Value.absent(),
    required String eventId,
    required String entityType,
    required String entityId,
    required String payloadJson,
    required String originDeviceId,
    required int createdAt,
  }) : eventId = Value(eventId),
       entityType = Value(entityType),
       entityId = Value(entityId),
       payloadJson = Value(payloadJson),
       originDeviceId = Value(originDeviceId),
       createdAt = Value(createdAt);
  static Insertable<SyncEvent> custom({
    Expression<int>? serverSeq,
    Expression<String>? eventId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? payloadJson,
    Expression<String>? originDeviceId,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (serverSeq != null) 'server_seq': serverSeq,
      if (eventId != null) 'event_id': eventId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (originDeviceId != null) 'origin_device_id': originDeviceId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SyncEventsCompanion copyWith({
    Value<int>? serverSeq,
    Value<String>? eventId,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? payloadJson,
    Value<String>? originDeviceId,
    Value<int>? createdAt,
  }) {
    return SyncEventsCompanion(
      serverSeq: serverSeq ?? this.serverSeq,
      eventId: eventId ?? this.eventId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      payloadJson: payloadJson ?? this.payloadJson,
      originDeviceId: originDeviceId ?? this.originDeviceId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (originDeviceId.present) {
      map['origin_device_id'] = Variable<String>(originDeviceId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncEventsCompanion(')
          ..write('serverSeq: $serverSeq, ')
          ..write('eventId: $eventId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('originDeviceId: $originDeviceId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SyncOutboxTable extends SyncOutbox
    with TableInfo<$SyncOutboxTable, SyncOutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _mutationIdMeta = const VerificationMeta(
    'mutationId',
  );
  @override
  late final GeneratedColumn<String> mutationId = GeneratedColumn<String>(
    'mutation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseServerSeqMeta = const VerificationMeta(
    'baseServerSeq',
  );
  @override
  late final GeneratedColumn<int> baseServerSeq = GeneratedColumn<int>(
    'base_server_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    mutationId,
    entityType,
    entityId,
    baseServerSeq,
    payloadJson,
    photoPath,
    createdAt,
    retryCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncOutboxData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('mutation_id')) {
      context.handle(
        _mutationIdMeta,
        mutationId.isAcceptableOrUnknown(data['mutation_id']!, _mutationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mutationIdMeta);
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
    if (data.containsKey('base_server_seq')) {
      context.handle(
        _baseServerSeqMeta,
        baseServerSeq.isAcceptableOrUnknown(
          data['base_server_seq']!,
          _baseServerSeqMeta,
        ),
      );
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
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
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
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {mutationId};
  @override
  SyncOutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOutboxData(
      mutationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mutation_id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      baseServerSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_server_seq'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
    );
  }

  @override
  $SyncOutboxTable createAlias(String alias) {
    return $SyncOutboxTable(attachedDatabase, alias);
  }
}

class SyncOutboxData extends DataClass implements Insertable<SyncOutboxData> {
  final String mutationId;
  final String entityType;
  final String entityId;
  final int baseServerSeq;
  final String payloadJson;
  final String? photoPath;
  final int createdAt;
  final int retryCount;
  const SyncOutboxData({
    required this.mutationId,
    required this.entityType,
    required this.entityId,
    required this.baseServerSeq,
    required this.payloadJson,
    this.photoPath,
    required this.createdAt,
    required this.retryCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['mutation_id'] = Variable<String>(mutationId);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['base_server_seq'] = Variable<int>(baseServerSeq);
    map['payload_json'] = Variable<String>(payloadJson);
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['retry_count'] = Variable<int>(retryCount);
    return map;
  }

  SyncOutboxCompanion toCompanion(bool nullToAbsent) {
    return SyncOutboxCompanion(
      mutationId: Value(mutationId),
      entityType: Value(entityType),
      entityId: Value(entityId),
      baseServerSeq: Value(baseServerSeq),
      payloadJson: Value(payloadJson),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      createdAt: Value(createdAt),
      retryCount: Value(retryCount),
    );
  }

  factory SyncOutboxData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOutboxData(
      mutationId: serializer.fromJson<String>(json['mutationId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      baseServerSeq: serializer.fromJson<int>(json['baseServerSeq']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'mutationId': serializer.toJson<String>(mutationId),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'baseServerSeq': serializer.toJson<int>(baseServerSeq),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'photoPath': serializer.toJson<String?>(photoPath),
      'createdAt': serializer.toJson<int>(createdAt),
      'retryCount': serializer.toJson<int>(retryCount),
    };
  }

  SyncOutboxData copyWith({
    String? mutationId,
    String? entityType,
    String? entityId,
    int? baseServerSeq,
    String? payloadJson,
    Value<String?> photoPath = const Value.absent(),
    int? createdAt,
    int? retryCount,
  }) => SyncOutboxData(
    mutationId: mutationId ?? this.mutationId,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    baseServerSeq: baseServerSeq ?? this.baseServerSeq,
    payloadJson: payloadJson ?? this.payloadJson,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    createdAt: createdAt ?? this.createdAt,
    retryCount: retryCount ?? this.retryCount,
  );
  SyncOutboxData copyWithCompanion(SyncOutboxCompanion data) {
    return SyncOutboxData(
      mutationId: data.mutationId.present
          ? data.mutationId.value
          : this.mutationId,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      baseServerSeq: data.baseServerSeq.present
          ? data.baseServerSeq.value
          : this.baseServerSeq,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxData(')
          ..write('mutationId: $mutationId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('baseServerSeq: $baseServerSeq, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('photoPath: $photoPath, ')
          ..write('createdAt: $createdAt, ')
          ..write('retryCount: $retryCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    mutationId,
    entityType,
    entityId,
    baseServerSeq,
    payloadJson,
    photoPath,
    createdAt,
    retryCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOutboxData &&
          other.mutationId == this.mutationId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.baseServerSeq == this.baseServerSeq &&
          other.payloadJson == this.payloadJson &&
          other.photoPath == this.photoPath &&
          other.createdAt == this.createdAt &&
          other.retryCount == this.retryCount);
}

class SyncOutboxCompanion extends UpdateCompanion<SyncOutboxData> {
  final Value<String> mutationId;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<int> baseServerSeq;
  final Value<String> payloadJson;
  final Value<String?> photoPath;
  final Value<int> createdAt;
  final Value<int> retryCount;
  final Value<int> rowid;
  const SyncOutboxCompanion({
    this.mutationId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.baseServerSeq = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncOutboxCompanion.insert({
    required String mutationId,
    required String entityType,
    required String entityId,
    this.baseServerSeq = const Value.absent(),
    required String payloadJson,
    this.photoPath = const Value.absent(),
    required int createdAt,
    this.retryCount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : mutationId = Value(mutationId),
       entityType = Value(entityType),
       entityId = Value(entityId),
       payloadJson = Value(payloadJson),
       createdAt = Value(createdAt);
  static Insertable<SyncOutboxData> custom({
    Expression<String>? mutationId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<int>? baseServerSeq,
    Expression<String>? payloadJson,
    Expression<String>? photoPath,
    Expression<int>? createdAt,
    Expression<int>? retryCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (mutationId != null) 'mutation_id': mutationId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (baseServerSeq != null) 'base_server_seq': baseServerSeq,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (photoPath != null) 'photo_path': photoPath,
      if (createdAt != null) 'created_at': createdAt,
      if (retryCount != null) 'retry_count': retryCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncOutboxCompanion copyWith({
    Value<String>? mutationId,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<int>? baseServerSeq,
    Value<String>? payloadJson,
    Value<String?>? photoPath,
    Value<int>? createdAt,
    Value<int>? retryCount,
    Value<int>? rowid,
  }) {
    return SyncOutboxCompanion(
      mutationId: mutationId ?? this.mutationId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      baseServerSeq: baseServerSeq ?? this.baseServerSeq,
      payloadJson: payloadJson ?? this.payloadJson,
      photoPath: photoPath ?? this.photoPath,
      createdAt: createdAt ?? this.createdAt,
      retryCount: retryCount ?? this.retryCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (mutationId.present) {
      map['mutation_id'] = Variable<String>(mutationId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (baseServerSeq.present) {
      map['base_server_seq'] = Variable<int>(baseServerSeq.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxCompanion(')
          ..write('mutationId: $mutationId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('baseServerSeq: $baseServerSeq, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('photoPath: $photoPath, ')
          ..write('createdAt: $createdAt, ')
          ..write('retryCount: $retryCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $StoreProfilesTable storeProfiles = $StoreProfilesTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $ItemsTable items = $ItemsTable(this);
  late final $SalesTable sales = $SalesTable(this);
  late final $SaleItemsTable saleItems = $SaleItemsTable(this);
  late final $StockMovementsTable stockMovements = $StockMovementsTable(this);
  late final $DeviceSettingsTableTable deviceSettingsTable =
      $DeviceSettingsTableTable(this);
  late final $PairedDevicesTable pairedDevices = $PairedDevicesTable(this);
  late final $SyncEventsTable syncEvents = $SyncEventsTable(this);
  late final $SyncOutboxTable syncOutbox = $SyncOutboxTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    storeProfiles,
    categories,
    items,
    sales,
    saleItems,
    stockMovements,
    deviceSettingsTable,
    pairedDevices,
    syncEvents,
    syncOutbox,
  ];
}

typedef $$StoreProfilesTableCreateCompanionBuilder =
    StoreProfilesCompanion Function({
      required String id,
      Value<String> storeName,
      required String updatedByDeviceId,
      required int updatedAt,
      Value<int> serverSeq,
      Value<int> rowid,
    });
typedef $$StoreProfilesTableUpdateCompanionBuilder =
    StoreProfilesCompanion Function({
      Value<String> id,
      Value<String> storeName,
      Value<String> updatedByDeviceId,
      Value<int> updatedAt,
      Value<int> serverSeq,
      Value<int> rowid,
    });

class $$StoreProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $StoreProfilesTable> {
  $$StoreProfilesTableFilterComposer({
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

  ColumnFilters<String> get storeName => $composableBuilder(
    column: $table.storeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedByDeviceId => $composableBuilder(
    column: $table.updatedByDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StoreProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $StoreProfilesTable> {
  $$StoreProfilesTableOrderingComposer({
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

  ColumnOrderings<String> get storeName => $composableBuilder(
    column: $table.storeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedByDeviceId => $composableBuilder(
    column: $table.updatedByDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoreProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoreProfilesTable> {
  $$StoreProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storeName =>
      $composableBuilder(column: $table.storeName, builder: (column) => column);

  GeneratedColumn<String> get updatedByDeviceId => $composableBuilder(
    column: $table.updatedByDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get serverSeq =>
      $composableBuilder(column: $table.serverSeq, builder: (column) => column);
}

class $$StoreProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StoreProfilesTable,
          StoreProfile,
          $$StoreProfilesTableFilterComposer,
          $$StoreProfilesTableOrderingComposer,
          $$StoreProfilesTableAnnotationComposer,
          $$StoreProfilesTableCreateCompanionBuilder,
          $$StoreProfilesTableUpdateCompanionBuilder,
          (
            StoreProfile,
            BaseReferences<_$AppDatabase, $StoreProfilesTable, StoreProfile>,
          ),
          StoreProfile,
          PrefetchHooks Function()
        > {
  $$StoreProfilesTableTableManager(_$AppDatabase db, $StoreProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoreProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoreProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoreProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeName = const Value.absent(),
                Value<String> updatedByDeviceId = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> serverSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoreProfilesCompanion(
                id: id,
                storeName: storeName,
                updatedByDeviceId: updatedByDeviceId,
                updatedAt: updatedAt,
                serverSeq: serverSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String> storeName = const Value.absent(),
                required String updatedByDeviceId,
                required int updatedAt,
                Value<int> serverSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoreProfilesCompanion.insert(
                id: id,
                storeName: storeName,
                updatedByDeviceId: updatedByDeviceId,
                updatedAt: updatedAt,
                serverSeq: serverSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoreProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StoreProfilesTable,
      StoreProfile,
      $$StoreProfilesTableFilterComposer,
      $$StoreProfilesTableOrderingComposer,
      $$StoreProfilesTableAnnotationComposer,
      $$StoreProfilesTableCreateCompanionBuilder,
      $$StoreProfilesTableUpdateCompanionBuilder,
      (
        StoreProfile,
        BaseReferences<_$AppDatabase, $StoreProfilesTable, StoreProfile>,
      ),
      StoreProfile,
      PrefetchHooks Function()
    >;
typedef $$CategoriesTableCreateCompanionBuilder =
    CategoriesCompanion Function({
      required String id,
      required String name,
      required String iconKey,
      Value<bool> isBuiltIn,
      Value<String?> builtInKey,
      Value<int> sortOrder,
      Value<bool> isDeleted,
      Value<int?> deletedAt,
      required String deviceId,
      required int createdAt,
      required int updatedAt,
      Value<int> serverSeq,
      Value<int> rowid,
    });
typedef $$CategoriesTableUpdateCompanionBuilder =
    CategoriesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> iconKey,
      Value<bool> isBuiltIn,
      Value<String?> builtInKey,
      Value<int> sortOrder,
      Value<bool> isDeleted,
      Value<int?> deletedAt,
      Value<String> deviceId,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> serverSeq,
      Value<int> rowid,
    });

final class $$CategoriesTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriesTable, Category> {
  $$CategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ItemsTable, List<Item>> _itemsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.items,
    aliasName: $_aliasNameGenerator(db.categories.id, db.items.categoryId),
  );

  $$ItemsTableProcessedTableManager get itemsRefs {
    final manager = $$ItemsTableTableManager(
      $_db,
      $_db.items,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_itemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBuiltIn => $composableBuilder(
    column: $table.isBuiltIn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get builtInKey => $composableBuilder(
    column: $table.builtInKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> itemsRefs(
    Expression<bool> Function($$ItemsTableFilterComposer f) f,
  ) {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableFilterComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBuiltIn => $composableBuilder(
    column: $table.isBuiltIn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get builtInKey => $composableBuilder(
    column: $table.builtInKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<bool> get isBuiltIn =>
      $composableBuilder(column: $table.isBuiltIn, builder: (column) => column);

  GeneratedColumn<String> get builtInKey => $composableBuilder(
    column: $table.builtInKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get serverSeq =>
      $composableBuilder(column: $table.serverSeq, builder: (column) => column);

  Expression<T> itemsRefs<T extends Object>(
    Expression<T> Function($$ItemsTableAnnotationComposer a) f,
  ) {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          Category,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (Category, $$CategoriesTableReferences),
          Category,
          PrefetchHooks Function({bool itemsRefs})
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<bool> isBuiltIn = const Value.absent(),
                Value<String?> builtInKey = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> serverSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                name: name,
                iconKey: iconKey,
                isBuiltIn: isBuiltIn,
                builtInKey: builtInKey,
                sortOrder: sortOrder,
                isDeleted: isDeleted,
                deletedAt: deletedAt,
                deviceId: deviceId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                serverSeq: serverSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String iconKey,
                Value<bool> isBuiltIn = const Value.absent(),
                Value<String?> builtInKey = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                required String deviceId,
                required int createdAt,
                required int updatedAt,
                Value<int> serverSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                name: name,
                iconKey: iconKey,
                isBuiltIn: isBuiltIn,
                builtInKey: builtInKey,
                sortOrder: sortOrder,
                isDeleted: isDeleted,
                deletedAt: deletedAt,
                deviceId: deviceId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                serverSeq: serverSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({itemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (itemsRefs) db.items],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (itemsRefs)
                    await $_getPrefetchedData<Category, $CategoriesTable, Item>(
                      currentTable: table,
                      referencedTable: $$CategoriesTableReferences
                          ._itemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CategoriesTableReferences(db, table, p0).itemsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.categoryId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      Category,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (Category, $$CategoriesTableReferences),
      Category,
      PrefetchHooks Function({bool itemsRefs})
    >;
typedef $$ItemsTableCreateCompanionBuilder =
    ItemsCompanion Function({
      required String id,
      required String name,
      required String categoryId,
      Value<String?> photoPath,
      Value<String?> photoHash,
      required int sellingPriceCentavos,
      Value<int?> costPriceCentavos,
      Value<bool> hasPackOption,
      Value<int?> piecesPerPack,
      Value<int?> packSellingPriceCentavos,
      Value<int?> packCostPriceCentavos,
      Value<int> lowStockThreshold,
      Value<bool> isDeleted,
      Value<int?> deletedAt,
      Value<int?> restoredAt,
      required String deviceId,
      required int createdAt,
      required int updatedAt,
      Value<int> serverSeq,
      Value<int> rowid,
    });
typedef $$ItemsTableUpdateCompanionBuilder =
    ItemsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> categoryId,
      Value<String?> photoPath,
      Value<String?> photoHash,
      Value<int> sellingPriceCentavos,
      Value<int?> costPriceCentavos,
      Value<bool> hasPackOption,
      Value<int?> piecesPerPack,
      Value<int?> packSellingPriceCentavos,
      Value<int?> packCostPriceCentavos,
      Value<int> lowStockThreshold,
      Value<bool> isDeleted,
      Value<int?> deletedAt,
      Value<int?> restoredAt,
      Value<String> deviceId,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> serverSeq,
      Value<int> rowid,
    });

final class $$ItemsTableReferences
    extends BaseReferences<_$AppDatabase, $ItemsTable, Item> {
  $$ItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) => db.categories
      .createAlias($_aliasNameGenerator(db.items.categoryId, db.categories.id));

  $$CategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<String>('category_id')!;

    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SaleItemsTable, List<SaleItem>>
  _saleItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.saleItems,
    aliasName: $_aliasNameGenerator(db.items.id, db.saleItems.itemId),
  );

  $$SaleItemsTableProcessedTableManager get saleItemsRefs {
    final manager = $$SaleItemsTableTableManager(
      $_db,
      $_db.saleItems,
    ).filter((f) => f.itemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_saleItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StockMovementsTable, List<StockMovement>>
  _stockMovementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.stockMovements,
    aliasName: $_aliasNameGenerator(db.items.id, db.stockMovements.itemId),
  );

  $$StockMovementsTableProcessedTableManager get stockMovementsRefs {
    final manager = $$StockMovementsTableTableManager(
      $_db,
      $_db.stockMovements,
    ).filter((f) => f.itemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockMovementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ItemsTableFilterComposer extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoHash => $composableBuilder(
    column: $table.photoHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sellingPriceCentavos => $composableBuilder(
    column: $table.sellingPriceCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costPriceCentavos => $composableBuilder(
    column: $table.costPriceCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasPackOption => $composableBuilder(
    column: $table.hasPackOption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get piecesPerPack => $composableBuilder(
    column: $table.piecesPerPack,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get packSellingPriceCentavos => $composableBuilder(
    column: $table.packSellingPriceCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get packCostPriceCentavos => $composableBuilder(
    column: $table.packCostPriceCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lowStockThreshold => $composableBuilder(
    column: $table.lowStockThreshold,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restoredAt => $composableBuilder(
    column: $table.restoredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> saleItemsRefs(
    Expression<bool> Function($$SaleItemsTableFilterComposer f) f,
  ) {
    final $$SaleItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saleItems,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleItemsTableFilterComposer(
            $db: $db,
            $table: $db.saleItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> stockMovementsRefs(
    Expression<bool> Function($$StockMovementsTableFilterComposer f) f,
  ) {
    final $$StockMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableFilterComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoHash => $composableBuilder(
    column: $table.photoHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sellingPriceCentavos => $composableBuilder(
    column: $table.sellingPriceCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costPriceCentavos => $composableBuilder(
    column: $table.costPriceCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasPackOption => $composableBuilder(
    column: $table.hasPackOption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get piecesPerPack => $composableBuilder(
    column: $table.piecesPerPack,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get packSellingPriceCentavos => $composableBuilder(
    column: $table.packSellingPriceCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get packCostPriceCentavos => $composableBuilder(
    column: $table.packCostPriceCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lowStockThreshold => $composableBuilder(
    column: $table.lowStockThreshold,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restoredAt => $composableBuilder(
    column: $table.restoredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get photoHash =>
      $composableBuilder(column: $table.photoHash, builder: (column) => column);

  GeneratedColumn<int> get sellingPriceCentavos => $composableBuilder(
    column: $table.sellingPriceCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get costPriceCentavos => $composableBuilder(
    column: $table.costPriceCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasPackOption => $composableBuilder(
    column: $table.hasPackOption,
    builder: (column) => column,
  );

  GeneratedColumn<int> get piecesPerPack => $composableBuilder(
    column: $table.piecesPerPack,
    builder: (column) => column,
  );

  GeneratedColumn<int> get packSellingPriceCentavos => $composableBuilder(
    column: $table.packSellingPriceCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get packCostPriceCentavos => $composableBuilder(
    column: $table.packCostPriceCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lowStockThreshold => $composableBuilder(
    column: $table.lowStockThreshold,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get restoredAt => $composableBuilder(
    column: $table.restoredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get serverSeq =>
      $composableBuilder(column: $table.serverSeq, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> saleItemsRefs<T extends Object>(
    Expression<T> Function($$SaleItemsTableAnnotationComposer a) f,
  ) {
    final $$SaleItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saleItems,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.saleItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> stockMovementsRefs<T extends Object>(
    Expression<T> Function($$StockMovementsTableAnnotationComposer a) f,
  ) {
    final $$StockMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItemsTable,
          Item,
          $$ItemsTableFilterComposer,
          $$ItemsTableOrderingComposer,
          $$ItemsTableAnnotationComposer,
          $$ItemsTableCreateCompanionBuilder,
          $$ItemsTableUpdateCompanionBuilder,
          (Item, $$ItemsTableReferences),
          Item,
          PrefetchHooks Function({
            bool categoryId,
            bool saleItemsRefs,
            bool stockMovementsRefs,
          })
        > {
  $$ItemsTableTableManager(_$AppDatabase db, $ItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String?> photoHash = const Value.absent(),
                Value<int> sellingPriceCentavos = const Value.absent(),
                Value<int?> costPriceCentavos = const Value.absent(),
                Value<bool> hasPackOption = const Value.absent(),
                Value<int?> piecesPerPack = const Value.absent(),
                Value<int?> packSellingPriceCentavos = const Value.absent(),
                Value<int?> packCostPriceCentavos = const Value.absent(),
                Value<int> lowStockThreshold = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int?> restoredAt = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> serverSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemsCompanion(
                id: id,
                name: name,
                categoryId: categoryId,
                photoPath: photoPath,
                photoHash: photoHash,
                sellingPriceCentavos: sellingPriceCentavos,
                costPriceCentavos: costPriceCentavos,
                hasPackOption: hasPackOption,
                piecesPerPack: piecesPerPack,
                packSellingPriceCentavos: packSellingPriceCentavos,
                packCostPriceCentavos: packCostPriceCentavos,
                lowStockThreshold: lowStockThreshold,
                isDeleted: isDeleted,
                deletedAt: deletedAt,
                restoredAt: restoredAt,
                deviceId: deviceId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                serverSeq: serverSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String categoryId,
                Value<String?> photoPath = const Value.absent(),
                Value<String?> photoHash = const Value.absent(),
                required int sellingPriceCentavos,
                Value<int?> costPriceCentavos = const Value.absent(),
                Value<bool> hasPackOption = const Value.absent(),
                Value<int?> piecesPerPack = const Value.absent(),
                Value<int?> packSellingPriceCentavos = const Value.absent(),
                Value<int?> packCostPriceCentavos = const Value.absent(),
                Value<int> lowStockThreshold = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int?> restoredAt = const Value.absent(),
                required String deviceId,
                required int createdAt,
                required int updatedAt,
                Value<int> serverSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemsCompanion.insert(
                id: id,
                name: name,
                categoryId: categoryId,
                photoPath: photoPath,
                photoHash: photoHash,
                sellingPriceCentavos: sellingPriceCentavos,
                costPriceCentavos: costPriceCentavos,
                hasPackOption: hasPackOption,
                piecesPerPack: piecesPerPack,
                packSellingPriceCentavos: packSellingPriceCentavos,
                packCostPriceCentavos: packCostPriceCentavos,
                lowStockThreshold: lowStockThreshold,
                isDeleted: isDeleted,
                deletedAt: deletedAt,
                restoredAt: restoredAt,
                deviceId: deviceId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                serverSeq: serverSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$ItemsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoryId = false,
                saleItemsRefs = false,
                stockMovementsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (saleItemsRefs) db.saleItems,
                    if (stockMovementsRefs) db.stockMovements,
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
                        if (categoryId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.categoryId,
                                    referencedTable: $$ItemsTableReferences
                                        ._categoryIdTable(db),
                                    referencedColumn: $$ItemsTableReferences
                                        ._categoryIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (saleItemsRefs)
                        await $_getPrefetchedData<Item, $ItemsTable, SaleItem>(
                          currentTable: table,
                          referencedTable: $$ItemsTableReferences
                              ._saleItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).saleItemsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.itemId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (stockMovementsRefs)
                        await $_getPrefetchedData<
                          Item,
                          $ItemsTable,
                          StockMovement
                        >(
                          currentTable: table,
                          referencedTable: $$ItemsTableReferences
                              ._stockMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).stockMovementsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.itemId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItemsTable,
      Item,
      $$ItemsTableFilterComposer,
      $$ItemsTableOrderingComposer,
      $$ItemsTableAnnotationComposer,
      $$ItemsTableCreateCompanionBuilder,
      $$ItemsTableUpdateCompanionBuilder,
      (Item, $$ItemsTableReferences),
      Item,
      PrefetchHooks Function({
        bool categoryId,
        bool saleItemsRefs,
        bool stockMovementsRefs,
      })
    >;
typedef $$SalesTableCreateCompanionBuilder =
    SalesCompanion Function({
      required String id,
      required int soldAt,
      required int totalCentavos,
      Value<int?> cashReceivedCentavos,
      Value<int?> changeCentavos,
      Value<bool> isVoided,
      Value<int?> voidedAt,
      Value<String?> voidedByDeviceId,
      required String deviceId,
      required int createdAt,
      required int updatedAt,
      Value<int> serverSeq,
      Value<int> rowid,
    });
typedef $$SalesTableUpdateCompanionBuilder =
    SalesCompanion Function({
      Value<String> id,
      Value<int> soldAt,
      Value<int> totalCentavos,
      Value<int?> cashReceivedCentavos,
      Value<int?> changeCentavos,
      Value<bool> isVoided,
      Value<int?> voidedAt,
      Value<String?> voidedByDeviceId,
      Value<String> deviceId,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> serverSeq,
      Value<int> rowid,
    });

final class $$SalesTableReferences
    extends BaseReferences<_$AppDatabase, $SalesTable, Sale> {
  $$SalesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SaleItemsTable, List<SaleItem>>
  _saleItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.saleItems,
    aliasName: $_aliasNameGenerator(db.sales.id, db.saleItems.saleId),
  );

  $$SaleItemsTableProcessedTableManager get saleItemsRefs {
    final manager = $$SaleItemsTableTableManager(
      $_db,
      $_db.saleItems,
    ).filter((f) => f.saleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_saleItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StockMovementsTable, List<StockMovement>>
  _stockMovementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.stockMovements,
    aliasName: $_aliasNameGenerator(db.sales.id, db.stockMovements.saleId),
  );

  $$StockMovementsTableProcessedTableManager get stockMovementsRefs {
    final manager = $$StockMovementsTableTableManager(
      $_db,
      $_db.stockMovements,
    ).filter((f) => f.saleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockMovementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SalesTableFilterComposer extends Composer<_$AppDatabase, $SalesTable> {
  $$SalesTableFilterComposer({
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

  ColumnFilters<int> get soldAt => $composableBuilder(
    column: $table.soldAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalCentavos => $composableBuilder(
    column: $table.totalCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cashReceivedCentavos => $composableBuilder(
    column: $table.cashReceivedCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get changeCentavos => $composableBuilder(
    column: $table.changeCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isVoided => $composableBuilder(
    column: $table.isVoided,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get voidedAt => $composableBuilder(
    column: $table.voidedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voidedByDeviceId => $composableBuilder(
    column: $table.voidedByDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> saleItemsRefs(
    Expression<bool> Function($$SaleItemsTableFilterComposer f) f,
  ) {
    final $$SaleItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saleItems,
      getReferencedColumn: (t) => t.saleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleItemsTableFilterComposer(
            $db: $db,
            $table: $db.saleItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> stockMovementsRefs(
    Expression<bool> Function($$StockMovementsTableFilterComposer f) f,
  ) {
    final $$StockMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.saleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableFilterComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SalesTableOrderingComposer
    extends Composer<_$AppDatabase, $SalesTable> {
  $$SalesTableOrderingComposer({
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

  ColumnOrderings<int> get soldAt => $composableBuilder(
    column: $table.soldAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalCentavos => $composableBuilder(
    column: $table.totalCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cashReceivedCentavos => $composableBuilder(
    column: $table.cashReceivedCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get changeCentavos => $composableBuilder(
    column: $table.changeCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isVoided => $composableBuilder(
    column: $table.isVoided,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get voidedAt => $composableBuilder(
    column: $table.voidedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voidedByDeviceId => $composableBuilder(
    column: $table.voidedByDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SalesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SalesTable> {
  $$SalesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get soldAt =>
      $composableBuilder(column: $table.soldAt, builder: (column) => column);

  GeneratedColumn<int> get totalCentavos => $composableBuilder(
    column: $table.totalCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cashReceivedCentavos => $composableBuilder(
    column: $table.cashReceivedCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get changeCentavos => $composableBuilder(
    column: $table.changeCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isVoided =>
      $composableBuilder(column: $table.isVoided, builder: (column) => column);

  GeneratedColumn<int> get voidedAt =>
      $composableBuilder(column: $table.voidedAt, builder: (column) => column);

  GeneratedColumn<String> get voidedByDeviceId => $composableBuilder(
    column: $table.voidedByDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get serverSeq =>
      $composableBuilder(column: $table.serverSeq, builder: (column) => column);

  Expression<T> saleItemsRefs<T extends Object>(
    Expression<T> Function($$SaleItemsTableAnnotationComposer a) f,
  ) {
    final $$SaleItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saleItems,
      getReferencedColumn: (t) => t.saleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.saleItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> stockMovementsRefs<T extends Object>(
    Expression<T> Function($$StockMovementsTableAnnotationComposer a) f,
  ) {
    final $$StockMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.saleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SalesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SalesTable,
          Sale,
          $$SalesTableFilterComposer,
          $$SalesTableOrderingComposer,
          $$SalesTableAnnotationComposer,
          $$SalesTableCreateCompanionBuilder,
          $$SalesTableUpdateCompanionBuilder,
          (Sale, $$SalesTableReferences),
          Sale,
          PrefetchHooks Function({bool saleItemsRefs, bool stockMovementsRefs})
        > {
  $$SalesTableTableManager(_$AppDatabase db, $SalesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SalesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SalesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SalesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> soldAt = const Value.absent(),
                Value<int> totalCentavos = const Value.absent(),
                Value<int?> cashReceivedCentavos = const Value.absent(),
                Value<int?> changeCentavos = const Value.absent(),
                Value<bool> isVoided = const Value.absent(),
                Value<int?> voidedAt = const Value.absent(),
                Value<String?> voidedByDeviceId = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> serverSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SalesCompanion(
                id: id,
                soldAt: soldAt,
                totalCentavos: totalCentavos,
                cashReceivedCentavos: cashReceivedCentavos,
                changeCentavos: changeCentavos,
                isVoided: isVoided,
                voidedAt: voidedAt,
                voidedByDeviceId: voidedByDeviceId,
                deviceId: deviceId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                serverSeq: serverSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int soldAt,
                required int totalCentavos,
                Value<int?> cashReceivedCentavos = const Value.absent(),
                Value<int?> changeCentavos = const Value.absent(),
                Value<bool> isVoided = const Value.absent(),
                Value<int?> voidedAt = const Value.absent(),
                Value<String?> voidedByDeviceId = const Value.absent(),
                required String deviceId,
                required int createdAt,
                required int updatedAt,
                Value<int> serverSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SalesCompanion.insert(
                id: id,
                soldAt: soldAt,
                totalCentavos: totalCentavos,
                cashReceivedCentavos: cashReceivedCentavos,
                changeCentavos: changeCentavos,
                isVoided: isVoided,
                voidedAt: voidedAt,
                voidedByDeviceId: voidedByDeviceId,
                deviceId: deviceId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                serverSeq: serverSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$SalesTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({saleItemsRefs = false, stockMovementsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (saleItemsRefs) db.saleItems,
                    if (stockMovementsRefs) db.stockMovements,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (saleItemsRefs)
                        await $_getPrefetchedData<Sale, $SalesTable, SaleItem>(
                          currentTable: table,
                          referencedTable: $$SalesTableReferences
                              ._saleItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SalesTableReferences(
                                db,
                                table,
                                p0,
                              ).saleItemsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.saleId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (stockMovementsRefs)
                        await $_getPrefetchedData<
                          Sale,
                          $SalesTable,
                          StockMovement
                        >(
                          currentTable: table,
                          referencedTable: $$SalesTableReferences
                              ._stockMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SalesTableReferences(
                                db,
                                table,
                                p0,
                              ).stockMovementsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.saleId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SalesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SalesTable,
      Sale,
      $$SalesTableFilterComposer,
      $$SalesTableOrderingComposer,
      $$SalesTableAnnotationComposer,
      $$SalesTableCreateCompanionBuilder,
      $$SalesTableUpdateCompanionBuilder,
      (Sale, $$SalesTableReferences),
      Sale,
      PrefetchHooks Function({bool saleItemsRefs, bool stockMovementsRefs})
    >;
typedef $$SaleItemsTableCreateCompanionBuilder =
    SaleItemsCompanion Function({
      required String id,
      required String saleId,
      required String itemId,
      required String itemNameSnapshot,
      required String categoryIdSnapshot,
      required String unitType,
      required int piecesPerUnit,
      required int quantity,
      required int unitPriceCentavos,
      Value<int?> unitCostCentavos,
      required int lineTotalCentavos,
      Value<int?> lineCostCentavos,
      required String deviceId,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$SaleItemsTableUpdateCompanionBuilder =
    SaleItemsCompanion Function({
      Value<String> id,
      Value<String> saleId,
      Value<String> itemId,
      Value<String> itemNameSnapshot,
      Value<String> categoryIdSnapshot,
      Value<String> unitType,
      Value<int> piecesPerUnit,
      Value<int> quantity,
      Value<int> unitPriceCentavos,
      Value<int?> unitCostCentavos,
      Value<int> lineTotalCentavos,
      Value<int?> lineCostCentavos,
      Value<String> deviceId,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$SaleItemsTableReferences
    extends BaseReferences<_$AppDatabase, $SaleItemsTable, SaleItem> {
  $$SaleItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SalesTable _saleIdTable(_$AppDatabase db) => db.sales.createAlias(
    $_aliasNameGenerator(db.saleItems.saleId, db.sales.id),
  );

  $$SalesTableProcessedTableManager get saleId {
    final $_column = $_itemColumn<String>('sale_id')!;

    final manager = $$SalesTableTableManager(
      $_db,
      $_db.sales,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_saleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ItemsTable _itemIdTable(_$AppDatabase db) => db.items.createAlias(
    $_aliasNameGenerator(db.saleItems.itemId, db.items.id),
  );

  $$ItemsTableProcessedTableManager get itemId {
    final $_column = $_itemColumn<String>('item_id')!;

    final manager = $$ItemsTableTableManager(
      $_db,
      $_db.items,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$StockMovementsTable, List<StockMovement>>
  _stockMovementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.stockMovements,
    aliasName: $_aliasNameGenerator(
      db.saleItems.id,
      db.stockMovements.saleItemId,
    ),
  );

  $$StockMovementsTableProcessedTableManager get stockMovementsRefs {
    final manager = $$StockMovementsTableTableManager(
      $_db,
      $_db.stockMovements,
    ).filter((f) => f.saleItemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockMovementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SaleItemsTableFilterComposer
    extends Composer<_$AppDatabase, $SaleItemsTable> {
  $$SaleItemsTableFilterComposer({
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

  ColumnFilters<String> get itemNameSnapshot => $composableBuilder(
    column: $table.itemNameSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryIdSnapshot => $composableBuilder(
    column: $table.categoryIdSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitType => $composableBuilder(
    column: $table.unitType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get piecesPerUnit => $composableBuilder(
    column: $table.piecesPerUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitPriceCentavos => $composableBuilder(
    column: $table.unitPriceCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitCostCentavos => $composableBuilder(
    column: $table.unitCostCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lineTotalCentavos => $composableBuilder(
    column: $table.lineTotalCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lineCostCentavos => $composableBuilder(
    column: $table.lineCostCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SalesTableFilterComposer get saleId {
    final $$SalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableFilterComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ItemsTableFilterComposer get itemId {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableFilterComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> stockMovementsRefs(
    Expression<bool> Function($$StockMovementsTableFilterComposer f) f,
  ) {
    final $$StockMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.saleItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableFilterComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SaleItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $SaleItemsTable> {
  $$SaleItemsTableOrderingComposer({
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

  ColumnOrderings<String> get itemNameSnapshot => $composableBuilder(
    column: $table.itemNameSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryIdSnapshot => $composableBuilder(
    column: $table.categoryIdSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitType => $composableBuilder(
    column: $table.unitType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get piecesPerUnit => $composableBuilder(
    column: $table.piecesPerUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitPriceCentavos => $composableBuilder(
    column: $table.unitPriceCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitCostCentavos => $composableBuilder(
    column: $table.unitCostCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lineTotalCentavos => $composableBuilder(
    column: $table.lineTotalCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lineCostCentavos => $composableBuilder(
    column: $table.lineCostCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SalesTableOrderingComposer get saleId {
    final $$SalesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableOrderingComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ItemsTableOrderingComposer get itemId {
    final $$ItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableOrderingComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SaleItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SaleItemsTable> {
  $$SaleItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get itemNameSnapshot => $composableBuilder(
    column: $table.itemNameSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryIdSnapshot => $composableBuilder(
    column: $table.categoryIdSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unitType =>
      $composableBuilder(column: $table.unitType, builder: (column) => column);

  GeneratedColumn<int> get piecesPerUnit => $composableBuilder(
    column: $table.piecesPerUnit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<int> get unitPriceCentavos => $composableBuilder(
    column: $table.unitPriceCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unitCostCentavos => $composableBuilder(
    column: $table.unitCostCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lineTotalCentavos => $composableBuilder(
    column: $table.lineTotalCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lineCostCentavos => $composableBuilder(
    column: $table.lineCostCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$SalesTableAnnotationComposer get saleId {
    final $$SalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableAnnotationComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ItemsTableAnnotationComposer get itemId {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> stockMovementsRefs<T extends Object>(
    Expression<T> Function($$StockMovementsTableAnnotationComposer a) f,
  ) {
    final $$StockMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.saleItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SaleItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SaleItemsTable,
          SaleItem,
          $$SaleItemsTableFilterComposer,
          $$SaleItemsTableOrderingComposer,
          $$SaleItemsTableAnnotationComposer,
          $$SaleItemsTableCreateCompanionBuilder,
          $$SaleItemsTableUpdateCompanionBuilder,
          (SaleItem, $$SaleItemsTableReferences),
          SaleItem,
          PrefetchHooks Function({
            bool saleId,
            bool itemId,
            bool stockMovementsRefs,
          })
        > {
  $$SaleItemsTableTableManager(_$AppDatabase db, $SaleItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SaleItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SaleItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SaleItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> saleId = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String> itemNameSnapshot = const Value.absent(),
                Value<String> categoryIdSnapshot = const Value.absent(),
                Value<String> unitType = const Value.absent(),
                Value<int> piecesPerUnit = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<int> unitPriceCentavos = const Value.absent(),
                Value<int?> unitCostCentavos = const Value.absent(),
                Value<int> lineTotalCentavos = const Value.absent(),
                Value<int?> lineCostCentavos = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SaleItemsCompanion(
                id: id,
                saleId: saleId,
                itemId: itemId,
                itemNameSnapshot: itemNameSnapshot,
                categoryIdSnapshot: categoryIdSnapshot,
                unitType: unitType,
                piecesPerUnit: piecesPerUnit,
                quantity: quantity,
                unitPriceCentavos: unitPriceCentavos,
                unitCostCentavos: unitCostCentavos,
                lineTotalCentavos: lineTotalCentavos,
                lineCostCentavos: lineCostCentavos,
                deviceId: deviceId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String saleId,
                required String itemId,
                required String itemNameSnapshot,
                required String categoryIdSnapshot,
                required String unitType,
                required int piecesPerUnit,
                required int quantity,
                required int unitPriceCentavos,
                Value<int?> unitCostCentavos = const Value.absent(),
                required int lineTotalCentavos,
                Value<int?> lineCostCentavos = const Value.absent(),
                required String deviceId,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => SaleItemsCompanion.insert(
                id: id,
                saleId: saleId,
                itemId: itemId,
                itemNameSnapshot: itemNameSnapshot,
                categoryIdSnapshot: categoryIdSnapshot,
                unitType: unitType,
                piecesPerUnit: piecesPerUnit,
                quantity: quantity,
                unitPriceCentavos: unitPriceCentavos,
                unitCostCentavos: unitCostCentavos,
                lineTotalCentavos: lineTotalCentavos,
                lineCostCentavos: lineCostCentavos,
                deviceId: deviceId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SaleItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({saleId = false, itemId = false, stockMovementsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (stockMovementsRefs) db.stockMovements,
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
                        if (saleId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.saleId,
                                    referencedTable: $$SaleItemsTableReferences
                                        ._saleIdTable(db),
                                    referencedColumn: $$SaleItemsTableReferences
                                        ._saleIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (itemId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.itemId,
                                    referencedTable: $$SaleItemsTableReferences
                                        ._itemIdTable(db),
                                    referencedColumn: $$SaleItemsTableReferences
                                        ._itemIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (stockMovementsRefs)
                        await $_getPrefetchedData<
                          SaleItem,
                          $SaleItemsTable,
                          StockMovement
                        >(
                          currentTable: table,
                          referencedTable: $$SaleItemsTableReferences
                              ._stockMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SaleItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).stockMovementsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.saleItemId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SaleItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SaleItemsTable,
      SaleItem,
      $$SaleItemsTableFilterComposer,
      $$SaleItemsTableOrderingComposer,
      $$SaleItemsTableAnnotationComposer,
      $$SaleItemsTableCreateCompanionBuilder,
      $$SaleItemsTableUpdateCompanionBuilder,
      (SaleItem, $$SaleItemsTableReferences),
      SaleItem,
      PrefetchHooks Function({
        bool saleId,
        bool itemId,
        bool stockMovementsRefs,
      })
    >;
typedef $$StockMovementsTableCreateCompanionBuilder =
    StockMovementsCompanion Function({
      required String id,
      required String itemId,
      required String movementType,
      required int deltaPieces,
      Value<String?> saleId,
      Value<String?> saleItemId,
      Value<String?> note,
      required String deviceId,
      required int createdAt,
      Value<int> serverSeq,
      Value<int> rowid,
    });
typedef $$StockMovementsTableUpdateCompanionBuilder =
    StockMovementsCompanion Function({
      Value<String> id,
      Value<String> itemId,
      Value<String> movementType,
      Value<int> deltaPieces,
      Value<String?> saleId,
      Value<String?> saleItemId,
      Value<String?> note,
      Value<String> deviceId,
      Value<int> createdAt,
      Value<int> serverSeq,
      Value<int> rowid,
    });

final class $$StockMovementsTableReferences
    extends BaseReferences<_$AppDatabase, $StockMovementsTable, StockMovement> {
  $$StockMovementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ItemsTable _itemIdTable(_$AppDatabase db) => db.items.createAlias(
    $_aliasNameGenerator(db.stockMovements.itemId, db.items.id),
  );

  $$ItemsTableProcessedTableManager get itemId {
    final $_column = $_itemColumn<String>('item_id')!;

    final manager = $$ItemsTableTableManager(
      $_db,
      $_db.items,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SalesTable _saleIdTable(_$AppDatabase db) => db.sales.createAlias(
    $_aliasNameGenerator(db.stockMovements.saleId, db.sales.id),
  );

  $$SalesTableProcessedTableManager? get saleId {
    final $_column = $_itemColumn<String>('sale_id');
    if ($_column == null) return null;
    final manager = $$SalesTableTableManager(
      $_db,
      $_db.sales,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_saleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SaleItemsTable _saleItemIdTable(_$AppDatabase db) =>
      db.saleItems.createAlias(
        $_aliasNameGenerator(db.stockMovements.saleItemId, db.saleItems.id),
      );

  $$SaleItemsTableProcessedTableManager? get saleItemId {
    final $_column = $_itemColumn<String>('sale_item_id');
    if ($_column == null) return null;
    final manager = $$SaleItemsTableTableManager(
      $_db,
      $_db.saleItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_saleItemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StockMovementsTableFilterComposer
    extends Composer<_$AppDatabase, $StockMovementsTable> {
  $$StockMovementsTableFilterComposer({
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

  ColumnFilters<String> get movementType => $composableBuilder(
    column: $table.movementType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deltaPieces => $composableBuilder(
    column: $table.deltaPieces,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnFilters(column),
  );

  $$ItemsTableFilterComposer get itemId {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableFilterComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SalesTableFilterComposer get saleId {
    final $$SalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableFilterComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SaleItemsTableFilterComposer get saleItemId {
    final $$SaleItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleItemId,
      referencedTable: $db.saleItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleItemsTableFilterComposer(
            $db: $db,
            $table: $db.saleItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockMovementsTableOrderingComposer
    extends Composer<_$AppDatabase, $StockMovementsTable> {
  $$StockMovementsTableOrderingComposer({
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

  ColumnOrderings<String> get movementType => $composableBuilder(
    column: $table.movementType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deltaPieces => $composableBuilder(
    column: $table.deltaPieces,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnOrderings(column),
  );

  $$ItemsTableOrderingComposer get itemId {
    final $$ItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableOrderingComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SalesTableOrderingComposer get saleId {
    final $$SalesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableOrderingComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SaleItemsTableOrderingComposer get saleItemId {
    final $$SaleItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleItemId,
      referencedTable: $db.saleItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleItemsTableOrderingComposer(
            $db: $db,
            $table: $db.saleItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockMovementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StockMovementsTable> {
  $$StockMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get movementType => $composableBuilder(
    column: $table.movementType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deltaPieces => $composableBuilder(
    column: $table.deltaPieces,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get serverSeq =>
      $composableBuilder(column: $table.serverSeq, builder: (column) => column);

  $$ItemsTableAnnotationComposer get itemId {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SalesTableAnnotationComposer get saleId {
    final $$SalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableAnnotationComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SaleItemsTableAnnotationComposer get saleItemId {
    final $$SaleItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleItemId,
      referencedTable: $db.saleItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.saleItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockMovementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StockMovementsTable,
          StockMovement,
          $$StockMovementsTableFilterComposer,
          $$StockMovementsTableOrderingComposer,
          $$StockMovementsTableAnnotationComposer,
          $$StockMovementsTableCreateCompanionBuilder,
          $$StockMovementsTableUpdateCompanionBuilder,
          (StockMovement, $$StockMovementsTableReferences),
          StockMovement,
          PrefetchHooks Function({bool itemId, bool saleId, bool saleItemId})
        > {
  $$StockMovementsTableTableManager(
    _$AppDatabase db,
    $StockMovementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockMovementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String> movementType = const Value.absent(),
                Value<int> deltaPieces = const Value.absent(),
                Value<String?> saleId = const Value.absent(),
                Value<String?> saleItemId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> serverSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockMovementsCompanion(
                id: id,
                itemId: itemId,
                movementType: movementType,
                deltaPieces: deltaPieces,
                saleId: saleId,
                saleItemId: saleItemId,
                note: note,
                deviceId: deviceId,
                createdAt: createdAt,
                serverSeq: serverSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String itemId,
                required String movementType,
                required int deltaPieces,
                Value<String?> saleId = const Value.absent(),
                Value<String?> saleItemId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required String deviceId,
                required int createdAt,
                Value<int> serverSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockMovementsCompanion.insert(
                id: id,
                itemId: itemId,
                movementType: movementType,
                deltaPieces: deltaPieces,
                saleId: saleId,
                saleItemId: saleItemId,
                note: note,
                deviceId: deviceId,
                createdAt: createdAt,
                serverSeq: serverSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$StockMovementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({itemId = false, saleId = false, saleItemId = false}) {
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
                        if (itemId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.itemId,
                                    referencedTable:
                                        $$StockMovementsTableReferences
                                            ._itemIdTable(db),
                                    referencedColumn:
                                        $$StockMovementsTableReferences
                                            ._itemIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (saleId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.saleId,
                                    referencedTable:
                                        $$StockMovementsTableReferences
                                            ._saleIdTable(db),
                                    referencedColumn:
                                        $$StockMovementsTableReferences
                                            ._saleIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (saleItemId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.saleItemId,
                                    referencedTable:
                                        $$StockMovementsTableReferences
                                            ._saleItemIdTable(db),
                                    referencedColumn:
                                        $$StockMovementsTableReferences
                                            ._saleItemIdTable(db)
                                            .id,
                                  )
                                  as T;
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

typedef $$StockMovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StockMovementsTable,
      StockMovement,
      $$StockMovementsTableFilterComposer,
      $$StockMovementsTableOrderingComposer,
      $$StockMovementsTableAnnotationComposer,
      $$StockMovementsTableCreateCompanionBuilder,
      $$StockMovementsTableUpdateCompanionBuilder,
      (StockMovement, $$StockMovementsTableReferences),
      StockMovement,
      PrefetchHooks Function({bool itemId, bool saleId, bool saleItemId})
    >;
typedef $$DeviceSettingsTableTableCreateCompanionBuilder =
    DeviceSettingsTableCompanion Function({
      Value<int> id,
      required String deviceId,
      required String deviceName,
      required String identityPublicKey,
      required String identityPrivateKey,
      Value<String> deviceRole,
      required String syncEpochId,
      Value<String?> pairedMainDeviceId,
      Value<String?> pairedMainPublicKey,
      Value<String?> pairedMainHost,
      Value<int?> pairedMainPort,
      Value<int> lastSyncedServerSeq,
      Value<String?> languageCode,
      Value<double> textScale,
      Value<String> itemViewMode,
      Value<String> itemCardSize,
      Value<String> salePanelSide,
      Value<double> salePanelWidth,
      Value<int?> lastBackupAt,
      Value<int> backupReminderDays,
    });
typedef $$DeviceSettingsTableTableUpdateCompanionBuilder =
    DeviceSettingsTableCompanion Function({
      Value<int> id,
      Value<String> deviceId,
      Value<String> deviceName,
      Value<String> identityPublicKey,
      Value<String> identityPrivateKey,
      Value<String> deviceRole,
      Value<String> syncEpochId,
      Value<String?> pairedMainDeviceId,
      Value<String?> pairedMainPublicKey,
      Value<String?> pairedMainHost,
      Value<int?> pairedMainPort,
      Value<int> lastSyncedServerSeq,
      Value<String?> languageCode,
      Value<double> textScale,
      Value<String> itemViewMode,
      Value<String> itemCardSize,
      Value<String> salePanelSide,
      Value<double> salePanelWidth,
      Value<int?> lastBackupAt,
      Value<int> backupReminderDays,
    });

class $$DeviceSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $DeviceSettingsTableTable> {
  $$DeviceSettingsTableTableFilterComposer({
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

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get identityPublicKey => $composableBuilder(
    column: $table.identityPublicKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get identityPrivateKey => $composableBuilder(
    column: $table.identityPrivateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceRole => $composableBuilder(
    column: $table.deviceRole,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncEpochId => $composableBuilder(
    column: $table.syncEpochId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pairedMainDeviceId => $composableBuilder(
    column: $table.pairedMainDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pairedMainPublicKey => $composableBuilder(
    column: $table.pairedMainPublicKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pairedMainHost => $composableBuilder(
    column: $table.pairedMainHost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pairedMainPort => $composableBuilder(
    column: $table.pairedMainPort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSyncedServerSeq => $composableBuilder(
    column: $table.lastSyncedServerSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get textScale => $composableBuilder(
    column: $table.textScale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemViewMode => $composableBuilder(
    column: $table.itemViewMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemCardSize => $composableBuilder(
    column: $table.itemCardSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get salePanelSide => $composableBuilder(
    column: $table.salePanelSide,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get salePanelWidth => $composableBuilder(
    column: $table.salePanelWidth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastBackupAt => $composableBuilder(
    column: $table.lastBackupAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get backupReminderDays => $composableBuilder(
    column: $table.backupReminderDays,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DeviceSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $DeviceSettingsTableTable> {
  $$DeviceSettingsTableTableOrderingComposer({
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

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get identityPublicKey => $composableBuilder(
    column: $table.identityPublicKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get identityPrivateKey => $composableBuilder(
    column: $table.identityPrivateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceRole => $composableBuilder(
    column: $table.deviceRole,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncEpochId => $composableBuilder(
    column: $table.syncEpochId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pairedMainDeviceId => $composableBuilder(
    column: $table.pairedMainDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pairedMainPublicKey => $composableBuilder(
    column: $table.pairedMainPublicKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pairedMainHost => $composableBuilder(
    column: $table.pairedMainHost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pairedMainPort => $composableBuilder(
    column: $table.pairedMainPort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSyncedServerSeq => $composableBuilder(
    column: $table.lastSyncedServerSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get textScale => $composableBuilder(
    column: $table.textScale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemViewMode => $composableBuilder(
    column: $table.itemViewMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemCardSize => $composableBuilder(
    column: $table.itemCardSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get salePanelSide => $composableBuilder(
    column: $table.salePanelSide,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get salePanelWidth => $composableBuilder(
    column: $table.salePanelWidth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastBackupAt => $composableBuilder(
    column: $table.lastBackupAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get backupReminderDays => $composableBuilder(
    column: $table.backupReminderDays,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DeviceSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeviceSettingsTableTable> {
  $$DeviceSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get identityPublicKey => $composableBuilder(
    column: $table.identityPublicKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get identityPrivateKey => $composableBuilder(
    column: $table.identityPrivateKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceRole => $composableBuilder(
    column: $table.deviceRole,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncEpochId => $composableBuilder(
    column: $table.syncEpochId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pairedMainDeviceId => $composableBuilder(
    column: $table.pairedMainDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pairedMainPublicKey => $composableBuilder(
    column: $table.pairedMainPublicKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pairedMainHost => $composableBuilder(
    column: $table.pairedMainHost,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pairedMainPort => $composableBuilder(
    column: $table.pairedMainPort,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSyncedServerSeq => $composableBuilder(
    column: $table.lastSyncedServerSeq,
    builder: (column) => column,
  );

  GeneratedColumn<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => column,
  );

  GeneratedColumn<double> get textScale =>
      $composableBuilder(column: $table.textScale, builder: (column) => column);

  GeneratedColumn<String> get itemViewMode => $composableBuilder(
    column: $table.itemViewMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get itemCardSize => $composableBuilder(
    column: $table.itemCardSize,
    builder: (column) => column,
  );

  GeneratedColumn<String> get salePanelSide => $composableBuilder(
    column: $table.salePanelSide,
    builder: (column) => column,
  );

  GeneratedColumn<double> get salePanelWidth => $composableBuilder(
    column: $table.salePanelWidth,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastBackupAt => $composableBuilder(
    column: $table.lastBackupAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get backupReminderDays => $composableBuilder(
    column: $table.backupReminderDays,
    builder: (column) => column,
  );
}

class $$DeviceSettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeviceSettingsTableTable,
          DeviceSettingsTableData,
          $$DeviceSettingsTableTableFilterComposer,
          $$DeviceSettingsTableTableOrderingComposer,
          $$DeviceSettingsTableTableAnnotationComposer,
          $$DeviceSettingsTableTableCreateCompanionBuilder,
          $$DeviceSettingsTableTableUpdateCompanionBuilder,
          (
            DeviceSettingsTableData,
            BaseReferences<
              _$AppDatabase,
              $DeviceSettingsTableTable,
              DeviceSettingsTableData
            >,
          ),
          DeviceSettingsTableData,
          PrefetchHooks Function()
        > {
  $$DeviceSettingsTableTableTableManager(
    _$AppDatabase db,
    $DeviceSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeviceSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeviceSettingsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DeviceSettingsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String> deviceName = const Value.absent(),
                Value<String> identityPublicKey = const Value.absent(),
                Value<String> identityPrivateKey = const Value.absent(),
                Value<String> deviceRole = const Value.absent(),
                Value<String> syncEpochId = const Value.absent(),
                Value<String?> pairedMainDeviceId = const Value.absent(),
                Value<String?> pairedMainPublicKey = const Value.absent(),
                Value<String?> pairedMainHost = const Value.absent(),
                Value<int?> pairedMainPort = const Value.absent(),
                Value<int> lastSyncedServerSeq = const Value.absent(),
                Value<String?> languageCode = const Value.absent(),
                Value<double> textScale = const Value.absent(),
                Value<String> itemViewMode = const Value.absent(),
                Value<String> itemCardSize = const Value.absent(),
                Value<String> salePanelSide = const Value.absent(),
                Value<double> salePanelWidth = const Value.absent(),
                Value<int?> lastBackupAt = const Value.absent(),
                Value<int> backupReminderDays = const Value.absent(),
              }) => DeviceSettingsTableCompanion(
                id: id,
                deviceId: deviceId,
                deviceName: deviceName,
                identityPublicKey: identityPublicKey,
                identityPrivateKey: identityPrivateKey,
                deviceRole: deviceRole,
                syncEpochId: syncEpochId,
                pairedMainDeviceId: pairedMainDeviceId,
                pairedMainPublicKey: pairedMainPublicKey,
                pairedMainHost: pairedMainHost,
                pairedMainPort: pairedMainPort,
                lastSyncedServerSeq: lastSyncedServerSeq,
                languageCode: languageCode,
                textScale: textScale,
                itemViewMode: itemViewMode,
                itemCardSize: itemCardSize,
                salePanelSide: salePanelSide,
                salePanelWidth: salePanelWidth,
                lastBackupAt: lastBackupAt,
                backupReminderDays: backupReminderDays,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String deviceId,
                required String deviceName,
                required String identityPublicKey,
                required String identityPrivateKey,
                Value<String> deviceRole = const Value.absent(),
                required String syncEpochId,
                Value<String?> pairedMainDeviceId = const Value.absent(),
                Value<String?> pairedMainPublicKey = const Value.absent(),
                Value<String?> pairedMainHost = const Value.absent(),
                Value<int?> pairedMainPort = const Value.absent(),
                Value<int> lastSyncedServerSeq = const Value.absent(),
                Value<String?> languageCode = const Value.absent(),
                Value<double> textScale = const Value.absent(),
                Value<String> itemViewMode = const Value.absent(),
                Value<String> itemCardSize = const Value.absent(),
                Value<String> salePanelSide = const Value.absent(),
                Value<double> salePanelWidth = const Value.absent(),
                Value<int?> lastBackupAt = const Value.absent(),
                Value<int> backupReminderDays = const Value.absent(),
              }) => DeviceSettingsTableCompanion.insert(
                id: id,
                deviceId: deviceId,
                deviceName: deviceName,
                identityPublicKey: identityPublicKey,
                identityPrivateKey: identityPrivateKey,
                deviceRole: deviceRole,
                syncEpochId: syncEpochId,
                pairedMainDeviceId: pairedMainDeviceId,
                pairedMainPublicKey: pairedMainPublicKey,
                pairedMainHost: pairedMainHost,
                pairedMainPort: pairedMainPort,
                lastSyncedServerSeq: lastSyncedServerSeq,
                languageCode: languageCode,
                textScale: textScale,
                itemViewMode: itemViewMode,
                itemCardSize: itemCardSize,
                salePanelSide: salePanelSide,
                salePanelWidth: salePanelWidth,
                lastBackupAt: lastBackupAt,
                backupReminderDays: backupReminderDays,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DeviceSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeviceSettingsTableTable,
      DeviceSettingsTableData,
      $$DeviceSettingsTableTableFilterComposer,
      $$DeviceSettingsTableTableOrderingComposer,
      $$DeviceSettingsTableTableAnnotationComposer,
      $$DeviceSettingsTableTableCreateCompanionBuilder,
      $$DeviceSettingsTableTableUpdateCompanionBuilder,
      (
        DeviceSettingsTableData,
        BaseReferences<
          _$AppDatabase,
          $DeviceSettingsTableTable,
          DeviceSettingsTableData
        >,
      ),
      DeviceSettingsTableData,
      PrefetchHooks Function()
    >;
typedef $$PairedDevicesTableCreateCompanionBuilder =
    PairedDevicesCompanion Function({
      required String deviceId,
      required String deviceName,
      required String publicKey,
      required String status,
      Value<int?> approvedAt,
      Value<int?> lastSeenAt,
      Value<int> rowid,
    });
typedef $$PairedDevicesTableUpdateCompanionBuilder =
    PairedDevicesCompanion Function({
      Value<String> deviceId,
      Value<String> deviceName,
      Value<String> publicKey,
      Value<String> status,
      Value<int?> approvedAt,
      Value<int?> lastSeenAt,
      Value<int> rowid,
    });

class $$PairedDevicesTableFilterComposer
    extends Composer<_$AppDatabase, $PairedDevicesTable> {
  $$PairedDevicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publicKey => $composableBuilder(
    column: $table.publicKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get approvedAt => $composableBuilder(
    column: $table.approvedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PairedDevicesTableOrderingComposer
    extends Composer<_$AppDatabase, $PairedDevicesTable> {
  $$PairedDevicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publicKey => $composableBuilder(
    column: $table.publicKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get approvedAt => $composableBuilder(
    column: $table.approvedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PairedDevicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PairedDevicesTable> {
  $$PairedDevicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get publicKey =>
      $composableBuilder(column: $table.publicKey, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get approvedAt => $composableBuilder(
    column: $table.approvedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => column,
  );
}

class $$PairedDevicesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PairedDevicesTable,
          PairedDevice,
          $$PairedDevicesTableFilterComposer,
          $$PairedDevicesTableOrderingComposer,
          $$PairedDevicesTableAnnotationComposer,
          $$PairedDevicesTableCreateCompanionBuilder,
          $$PairedDevicesTableUpdateCompanionBuilder,
          (
            PairedDevice,
            BaseReferences<_$AppDatabase, $PairedDevicesTable, PairedDevice>,
          ),
          PairedDevice,
          PrefetchHooks Function()
        > {
  $$PairedDevicesTableTableManager(_$AppDatabase db, $PairedDevicesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PairedDevicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PairedDevicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PairedDevicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> deviceId = const Value.absent(),
                Value<String> deviceName = const Value.absent(),
                Value<String> publicKey = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> approvedAt = const Value.absent(),
                Value<int?> lastSeenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PairedDevicesCompanion(
                deviceId: deviceId,
                deviceName: deviceName,
                publicKey: publicKey,
                status: status,
                approvedAt: approvedAt,
                lastSeenAt: lastSeenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String deviceId,
                required String deviceName,
                required String publicKey,
                required String status,
                Value<int?> approvedAt = const Value.absent(),
                Value<int?> lastSeenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PairedDevicesCompanion.insert(
                deviceId: deviceId,
                deviceName: deviceName,
                publicKey: publicKey,
                status: status,
                approvedAt: approvedAt,
                lastSeenAt: lastSeenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PairedDevicesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PairedDevicesTable,
      PairedDevice,
      $$PairedDevicesTableFilterComposer,
      $$PairedDevicesTableOrderingComposer,
      $$PairedDevicesTableAnnotationComposer,
      $$PairedDevicesTableCreateCompanionBuilder,
      $$PairedDevicesTableUpdateCompanionBuilder,
      (
        PairedDevice,
        BaseReferences<_$AppDatabase, $PairedDevicesTable, PairedDevice>,
      ),
      PairedDevice,
      PrefetchHooks Function()
    >;
typedef $$SyncEventsTableCreateCompanionBuilder =
    SyncEventsCompanion Function({
      Value<int> serverSeq,
      required String eventId,
      required String entityType,
      required String entityId,
      required String payloadJson,
      required String originDeviceId,
      required int createdAt,
    });
typedef $$SyncEventsTableUpdateCompanionBuilder =
    SyncEventsCompanion Function({
      Value<int> serverSeq,
      Value<String> eventId,
      Value<String> entityType,
      Value<String> entityId,
      Value<String> payloadJson,
      Value<String> originDeviceId,
      Value<int> createdAt,
    });

class $$SyncEventsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncEventsTable> {
  $$SyncEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncEventsTable> {
  $$SyncEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get serverSeq => $composableBuilder(
    column: $table.serverSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncEventsTable> {
  $$SyncEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get serverSeq =>
      $composableBuilder(column: $table.serverSeq, builder: (column) => column);

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SyncEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncEventsTable,
          SyncEvent,
          $$SyncEventsTableFilterComposer,
          $$SyncEventsTableOrderingComposer,
          $$SyncEventsTableAnnotationComposer,
          $$SyncEventsTableCreateCompanionBuilder,
          $$SyncEventsTableUpdateCompanionBuilder,
          (
            SyncEvent,
            BaseReferences<_$AppDatabase, $SyncEventsTable, SyncEvent>,
          ),
          SyncEvent,
          PrefetchHooks Function()
        > {
  $$SyncEventsTableTableManager(_$AppDatabase db, $SyncEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> serverSeq = const Value.absent(),
                Value<String> eventId = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String> originDeviceId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
              }) => SyncEventsCompanion(
                serverSeq: serverSeq,
                eventId: eventId,
                entityType: entityType,
                entityId: entityId,
                payloadJson: payloadJson,
                originDeviceId: originDeviceId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> serverSeq = const Value.absent(),
                required String eventId,
                required String entityType,
                required String entityId,
                required String payloadJson,
                required String originDeviceId,
                required int createdAt,
              }) => SyncEventsCompanion.insert(
                serverSeq: serverSeq,
                eventId: eventId,
                entityType: entityType,
                entityId: entityId,
                payloadJson: payloadJson,
                originDeviceId: originDeviceId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncEventsTable,
      SyncEvent,
      $$SyncEventsTableFilterComposer,
      $$SyncEventsTableOrderingComposer,
      $$SyncEventsTableAnnotationComposer,
      $$SyncEventsTableCreateCompanionBuilder,
      $$SyncEventsTableUpdateCompanionBuilder,
      (SyncEvent, BaseReferences<_$AppDatabase, $SyncEventsTable, SyncEvent>),
      SyncEvent,
      PrefetchHooks Function()
    >;
typedef $$SyncOutboxTableCreateCompanionBuilder =
    SyncOutboxCompanion Function({
      required String mutationId,
      required String entityType,
      required String entityId,
      Value<int> baseServerSeq,
      required String payloadJson,
      Value<String?> photoPath,
      required int createdAt,
      Value<int> retryCount,
      Value<int> rowid,
    });
typedef $$SyncOutboxTableUpdateCompanionBuilder =
    SyncOutboxCompanion Function({
      Value<String> mutationId,
      Value<String> entityType,
      Value<String> entityId,
      Value<int> baseServerSeq,
      Value<String> payloadJson,
      Value<String?> photoPath,
      Value<int> createdAt,
      Value<int> retryCount,
      Value<int> rowid,
    });

class $$SyncOutboxTableFilterComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get baseServerSeq => $composableBuilder(
    column: $table.baseServerSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncOutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get baseServerSeq => $composableBuilder(
    column: $table.baseServerSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncOutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<int> get baseServerSeq => $composableBuilder(
    column: $table.baseServerSeq,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );
}

class $$SyncOutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncOutboxTable,
          SyncOutboxData,
          $$SyncOutboxTableFilterComposer,
          $$SyncOutboxTableOrderingComposer,
          $$SyncOutboxTableAnnotationComposer,
          $$SyncOutboxTableCreateCompanionBuilder,
          $$SyncOutboxTableUpdateCompanionBuilder,
          (
            SyncOutboxData,
            BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxData>,
          ),
          SyncOutboxData,
          PrefetchHooks Function()
        > {
  $$SyncOutboxTableTableManager(_$AppDatabase db, $SyncOutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> mutationId = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<int> baseServerSeq = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncOutboxCompanion(
                mutationId: mutationId,
                entityType: entityType,
                entityId: entityId,
                baseServerSeq: baseServerSeq,
                payloadJson: payloadJson,
                photoPath: photoPath,
                createdAt: createdAt,
                retryCount: retryCount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String mutationId,
                required String entityType,
                required String entityId,
                Value<int> baseServerSeq = const Value.absent(),
                required String payloadJson,
                Value<String?> photoPath = const Value.absent(),
                required int createdAt,
                Value<int> retryCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncOutboxCompanion.insert(
                mutationId: mutationId,
                entityType: entityType,
                entityId: entityId,
                baseServerSeq: baseServerSeq,
                payloadJson: payloadJson,
                photoPath: photoPath,
                createdAt: createdAt,
                retryCount: retryCount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncOutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncOutboxTable,
      SyncOutboxData,
      $$SyncOutboxTableFilterComposer,
      $$SyncOutboxTableOrderingComposer,
      $$SyncOutboxTableAnnotationComposer,
      $$SyncOutboxTableCreateCompanionBuilder,
      $$SyncOutboxTableUpdateCompanionBuilder,
      (
        SyncOutboxData,
        BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxData>,
      ),
      SyncOutboxData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$StoreProfilesTableTableManager get storeProfiles =>
      $$StoreProfilesTableTableManager(_db, _db.storeProfiles);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$ItemsTableTableManager get items =>
      $$ItemsTableTableManager(_db, _db.items);
  $$SalesTableTableManager get sales =>
      $$SalesTableTableManager(_db, _db.sales);
  $$SaleItemsTableTableManager get saleItems =>
      $$SaleItemsTableTableManager(_db, _db.saleItems);
  $$StockMovementsTableTableManager get stockMovements =>
      $$StockMovementsTableTableManager(_db, _db.stockMovements);
  $$DeviceSettingsTableTableTableManager get deviceSettingsTable =>
      $$DeviceSettingsTableTableTableManager(_db, _db.deviceSettingsTable);
  $$PairedDevicesTableTableManager get pairedDevices =>
      $$PairedDevicesTableTableManager(_db, _db.pairedDevices);
  $$SyncEventsTableTableManager get syncEvents =>
      $$SyncEventsTableTableManager(_db, _db.syncEvents);
  $$SyncOutboxTableTableManager get syncOutbox =>
      $$SyncOutboxTableTableManager(_db, _db.syncOutbox);
}

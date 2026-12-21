// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base.dart';

// ignore_for_file: type=lint
class Vehicles extends Table with TableInfo<Vehicles, Vehicle> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Vehicles(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY',
  );
  static const VerificationMeta _nicknameMeta = const VerificationMeta(
    'nickname',
  );
  late final GeneratedColumn<String> nickname = GeneratedColumn<String>(
    'nickname',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(nickname)) > 0)',
  );
  static const VerificationMeta _makeMeta = const VerificationMeta('make');
  late final GeneratedColumn<String> make = GeneratedColumn<String>(
    'make',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _modelYearMeta = const VerificationMeta(
    'modelYear',
  );
  late final GeneratedColumn<int> modelYear = GeneratedColumn<int>(
    'model_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (model_year BETWEEN 1900 AND 2100)',
  );
  static const VerificationMeta _displacementCcMeta = const VerificationMeta(
    'displacementCc',
  );
  late final GeneratedColumn<int> displacementCc = GeneratedColumn<int>(
    'displacement_cc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (displacement_cc > 0)',
  );
  static const VerificationMeta _engineTypeMeta = const VerificationMeta(
    'engineType',
  );
  late final GeneratedColumn<String> engineType = GeneratedColumn<String>(
    'engine_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _fuelSystemMeta = const VerificationMeta(
    'fuelSystem',
  );
  late final GeneratedColumn<String> fuelSystem = GeneratedColumn<String>(
    'fuel_system',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'CHECK (fuel_system IN (\'carburetor\', \'injection\', \'electric\', \'other\'))',
  );
  static const VerificationMeta _finalDriveMeta = const VerificationMeta(
    'finalDrive',
  );
  late final GeneratedColumn<String> finalDrive = GeneratedColumn<String>(
    'final_drive',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'CHECK (final_drive IN (\'chain\', \'belt\', \'shaft\', \'cvt\', \'other\'))',
  );
  static const VerificationMeta _licensePlateMeta = const VerificationMeta(
    'licensePlate',
  );
  late final GeneratedColumn<String> licensePlate = GeneratedColumn<String>(
    'license_plate',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _vinMeta = const VerificationMeta('vin');
  late final GeneratedColumn<String> vin = GeneratedColumn<String>(
    'vin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _acquiredOnMeta = const VerificationMeta(
    'acquiredOn',
  );
  late final GeneratedColumn<String> acquiredOn = GeneratedColumn<String>(
    'acquired_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (acquired_on IS date(acquired_on))',
  );
  static const VerificationMeta _purchasePriceMinorMeta =
      const VerificationMeta('purchasePriceMinor');
  late final GeneratedColumn<int> purchasePriceMinor = GeneratedColumn<int>(
    'purchase_price_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (purchase_price_minor >= 0)',
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'COP\' CHECK (length(currency) = 3)',
    defaultValue: const CustomExpression('\'COP\''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT \'active\' CHECK (status IN (\'active\', \'archived\', \'sold\'))',
    defaultValue: const CustomExpression('\'active\''),
  );
  static const VerificationMeta _soldOnMeta = const VerificationMeta('soldOn');
  late final GeneratedColumn<String> soldOn = GeneratedColumn<String>(
    'sold_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (sold_on IS date(sold_on))',
  );
  static const VerificationMeta _soldPriceMinorMeta = const VerificationMeta(
    'soldPriceMinor',
  );
  late final GeneratedColumn<int> soldPriceMinor = GeneratedColumn<int>(
    'sold_price_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (sold_price_minor >= 0)',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nickname,
    make,
    model,
    modelYear,
    displacementCc,
    engineType,
    fuelSystem,
    finalDrive,
    licensePlate,
    vin,
    acquiredOn,
    purchasePriceMinor,
    currency,
    status,
    soldOn,
    soldPriceMinor,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vehicles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Vehicle> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nickname')) {
      context.handle(
        _nicknameMeta,
        nickname.isAcceptableOrUnknown(data['nickname']!, _nicknameMeta),
      );
    } else if (isInserting) {
      context.missing(_nicknameMeta);
    }
    if (data.containsKey('make')) {
      context.handle(
        _makeMeta,
        make.isAcceptableOrUnknown(data['make']!, _makeMeta),
      );
    } else if (isInserting) {
      context.missing(_makeMeta);
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    } else if (isInserting) {
      context.missing(_modelMeta);
    }
    if (data.containsKey('model_year')) {
      context.handle(
        _modelYearMeta,
        modelYear.isAcceptableOrUnknown(data['model_year']!, _modelYearMeta),
      );
    }
    if (data.containsKey('displacement_cc')) {
      context.handle(
        _displacementCcMeta,
        displacementCc.isAcceptableOrUnknown(
          data['displacement_cc']!,
          _displacementCcMeta,
        ),
      );
    }
    if (data.containsKey('engine_type')) {
      context.handle(
        _engineTypeMeta,
        engineType.isAcceptableOrUnknown(data['engine_type']!, _engineTypeMeta),
      );
    }
    if (data.containsKey('fuel_system')) {
      context.handle(
        _fuelSystemMeta,
        fuelSystem.isAcceptableOrUnknown(data['fuel_system']!, _fuelSystemMeta),
      );
    }
    if (data.containsKey('final_drive')) {
      context.handle(
        _finalDriveMeta,
        finalDrive.isAcceptableOrUnknown(data['final_drive']!, _finalDriveMeta),
      );
    }
    if (data.containsKey('license_plate')) {
      context.handle(
        _licensePlateMeta,
        licensePlate.isAcceptableOrUnknown(
          data['license_plate']!,
          _licensePlateMeta,
        ),
      );
    }
    if (data.containsKey('vin')) {
      context.handle(
        _vinMeta,
        vin.isAcceptableOrUnknown(data['vin']!, _vinMeta),
      );
    }
    if (data.containsKey('acquired_on')) {
      context.handle(
        _acquiredOnMeta,
        acquiredOn.isAcceptableOrUnknown(data['acquired_on']!, _acquiredOnMeta),
      );
    }
    if (data.containsKey('purchase_price_minor')) {
      context.handle(
        _purchasePriceMinorMeta,
        purchasePriceMinor.isAcceptableOrUnknown(
          data['purchase_price_minor']!,
          _purchasePriceMinorMeta,
        ),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('sold_on')) {
      context.handle(
        _soldOnMeta,
        soldOn.isAcceptableOrUnknown(data['sold_on']!, _soldOnMeta),
      );
    }
    if (data.containsKey('sold_price_minor')) {
      context.handle(
        _soldPriceMinorMeta,
        soldPriceMinor.isAcceptableOrUnknown(
          data['sold_price_minor']!,
          _soldPriceMinorMeta,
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
    if (data.containsKey('hlc')) {
      context.handle(
        _hlcMeta,
        hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta),
      );
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Vehicle map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Vehicle(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nickname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nickname'],
      )!,
      make: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}make'],
      )!,
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      )!,
      modelYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}model_year'],
      ),
      displacementCc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}displacement_cc'],
      ),
      engineType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}engine_type'],
      ),
      fuelSystem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fuel_system'],
      ),
      finalDrive: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}final_drive'],
      ),
      licensePlate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}license_plate'],
      ),
      vin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vin'],
      ),
      acquiredOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}acquired_on'],
      ),
      purchasePriceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}purchase_price_minor'],
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      soldOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sold_on'],
      ),
      soldPriceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sold_price_minor'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      hlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hlc'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
    );
  }

  @override
  Vehicles createAlias(String alias) {
    return Vehicles(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class Vehicle extends DataClass implements Insertable<Vehicle> {
  final String id;
  final String nickname;
  final String make;
  final String model;
  final int? modelYear;
  final int? displacementCc;
  final String? engineType;

  /// '4T monocilíndrico', '2T'...
  final String? fuelSystem;
  final String? finalDrive;
  final String? licensePlate;

  /// SENSIBLE
  final String? vin;

  /// SENSIBLE
  final String? acquiredOn;
  final int? purchasePriceMinor;
  final String currency;
  final String status;
  final String? soldOn;
  final int? soldPriceMinor;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String hlc;
  final String deviceId;
  const Vehicle({
    required this.id,
    required this.nickname,
    required this.make,
    required this.model,
    this.modelYear,
    this.displacementCc,
    this.engineType,
    this.fuelSystem,
    this.finalDrive,
    this.licensePlate,
    this.vin,
    this.acquiredOn,
    this.purchasePriceMinor,
    required this.currency,
    required this.status,
    this.soldOn,
    this.soldPriceMinor,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.hlc,
    required this.deviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nickname'] = Variable<String>(nickname);
    map['make'] = Variable<String>(make);
    map['model'] = Variable<String>(model);
    if (!nullToAbsent || modelYear != null) {
      map['model_year'] = Variable<int>(modelYear);
    }
    if (!nullToAbsent || displacementCc != null) {
      map['displacement_cc'] = Variable<int>(displacementCc);
    }
    if (!nullToAbsent || engineType != null) {
      map['engine_type'] = Variable<String>(engineType);
    }
    if (!nullToAbsent || fuelSystem != null) {
      map['fuel_system'] = Variable<String>(fuelSystem);
    }
    if (!nullToAbsent || finalDrive != null) {
      map['final_drive'] = Variable<String>(finalDrive);
    }
    if (!nullToAbsent || licensePlate != null) {
      map['license_plate'] = Variable<String>(licensePlate);
    }
    if (!nullToAbsent || vin != null) {
      map['vin'] = Variable<String>(vin);
    }
    if (!nullToAbsent || acquiredOn != null) {
      map['acquired_on'] = Variable<String>(acquiredOn);
    }
    if (!nullToAbsent || purchasePriceMinor != null) {
      map['purchase_price_minor'] = Variable<int>(purchasePriceMinor);
    }
    map['currency'] = Variable<String>(currency);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || soldOn != null) {
      map['sold_on'] = Variable<String>(soldOn);
    }
    if (!nullToAbsent || soldPriceMinor != null) {
      map['sold_price_minor'] = Variable<int>(soldPriceMinor);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['hlc'] = Variable<String>(hlc);
    map['device_id'] = Variable<String>(deviceId);
    return map;
  }

  VehiclesCompanion toCompanion(bool nullToAbsent) {
    return VehiclesCompanion(
      id: Value(id),
      nickname: Value(nickname),
      make: Value(make),
      model: Value(model),
      modelYear: modelYear == null && nullToAbsent
          ? const Value.absent()
          : Value(modelYear),
      displacementCc: displacementCc == null && nullToAbsent
          ? const Value.absent()
          : Value(displacementCc),
      engineType: engineType == null && nullToAbsent
          ? const Value.absent()
          : Value(engineType),
      fuelSystem: fuelSystem == null && nullToAbsent
          ? const Value.absent()
          : Value(fuelSystem),
      finalDrive: finalDrive == null && nullToAbsent
          ? const Value.absent()
          : Value(finalDrive),
      licensePlate: licensePlate == null && nullToAbsent
          ? const Value.absent()
          : Value(licensePlate),
      vin: vin == null && nullToAbsent ? const Value.absent() : Value(vin),
      acquiredOn: acquiredOn == null && nullToAbsent
          ? const Value.absent()
          : Value(acquiredOn),
      purchasePriceMinor: purchasePriceMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(purchasePriceMinor),
      currency: Value(currency),
      status: Value(status),
      soldOn: soldOn == null && nullToAbsent
          ? const Value.absent()
          : Value(soldOn),
      soldPriceMinor: soldPriceMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(soldPriceMinor),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      hlc: Value(hlc),
      deviceId: Value(deviceId),
    );
  }

  factory Vehicle.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Vehicle(
      id: serializer.fromJson<String>(json['id']),
      nickname: serializer.fromJson<String>(json['nickname']),
      make: serializer.fromJson<String>(json['make']),
      model: serializer.fromJson<String>(json['model']),
      modelYear: serializer.fromJson<int?>(json['model_year']),
      displacementCc: serializer.fromJson<int?>(json['displacement_cc']),
      engineType: serializer.fromJson<String?>(json['engine_type']),
      fuelSystem: serializer.fromJson<String?>(json['fuel_system']),
      finalDrive: serializer.fromJson<String?>(json['final_drive']),
      licensePlate: serializer.fromJson<String?>(json['license_plate']),
      vin: serializer.fromJson<String?>(json['vin']),
      acquiredOn: serializer.fromJson<String?>(json['acquired_on']),
      purchasePriceMinor: serializer.fromJson<int?>(
        json['purchase_price_minor'],
      ),
      currency: serializer.fromJson<String>(json['currency']),
      status: serializer.fromJson<String>(json['status']),
      soldOn: serializer.fromJson<String?>(json['sold_on']),
      soldPriceMinor: serializer.fromJson<int?>(json['sold_price_minor']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      deletedAt: serializer.fromJson<int?>(json['deleted_at']),
      hlc: serializer.fromJson<String>(json['hlc']),
      deviceId: serializer.fromJson<String>(json['device_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nickname': serializer.toJson<String>(nickname),
      'make': serializer.toJson<String>(make),
      'model': serializer.toJson<String>(model),
      'model_year': serializer.toJson<int?>(modelYear),
      'displacement_cc': serializer.toJson<int?>(displacementCc),
      'engine_type': serializer.toJson<String?>(engineType),
      'fuel_system': serializer.toJson<String?>(fuelSystem),
      'final_drive': serializer.toJson<String?>(finalDrive),
      'license_plate': serializer.toJson<String?>(licensePlate),
      'vin': serializer.toJson<String?>(vin),
      'acquired_on': serializer.toJson<String?>(acquiredOn),
      'purchase_price_minor': serializer.toJson<int?>(purchasePriceMinor),
      'currency': serializer.toJson<String>(currency),
      'status': serializer.toJson<String>(status),
      'sold_on': serializer.toJson<String?>(soldOn),
      'sold_price_minor': serializer.toJson<int?>(soldPriceMinor),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'deleted_at': serializer.toJson<int?>(deletedAt),
      'hlc': serializer.toJson<String>(hlc),
      'device_id': serializer.toJson<String>(deviceId),
    };
  }

  Vehicle copyWith({
    String? id,
    String? nickname,
    String? make,
    String? model,
    Value<int?> modelYear = const Value.absent(),
    Value<int?> displacementCc = const Value.absent(),
    Value<String?> engineType = const Value.absent(),
    Value<String?> fuelSystem = const Value.absent(),
    Value<String?> finalDrive = const Value.absent(),
    Value<String?> licensePlate = const Value.absent(),
    Value<String?> vin = const Value.absent(),
    Value<String?> acquiredOn = const Value.absent(),
    Value<int?> purchasePriceMinor = const Value.absent(),
    String? currency,
    String? status,
    Value<String?> soldOn = const Value.absent(),
    Value<int?> soldPriceMinor = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? hlc,
    String? deviceId,
  }) => Vehicle(
    id: id ?? this.id,
    nickname: nickname ?? this.nickname,
    make: make ?? this.make,
    model: model ?? this.model,
    modelYear: modelYear.present ? modelYear.value : this.modelYear,
    displacementCc: displacementCc.present
        ? displacementCc.value
        : this.displacementCc,
    engineType: engineType.present ? engineType.value : this.engineType,
    fuelSystem: fuelSystem.present ? fuelSystem.value : this.fuelSystem,
    finalDrive: finalDrive.present ? finalDrive.value : this.finalDrive,
    licensePlate: licensePlate.present ? licensePlate.value : this.licensePlate,
    vin: vin.present ? vin.value : this.vin,
    acquiredOn: acquiredOn.present ? acquiredOn.value : this.acquiredOn,
    purchasePriceMinor: purchasePriceMinor.present
        ? purchasePriceMinor.value
        : this.purchasePriceMinor,
    currency: currency ?? this.currency,
    status: status ?? this.status,
    soldOn: soldOn.present ? soldOn.value : this.soldOn,
    soldPriceMinor: soldPriceMinor.present
        ? soldPriceMinor.value
        : this.soldPriceMinor,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    hlc: hlc ?? this.hlc,
    deviceId: deviceId ?? this.deviceId,
  );
  Vehicle copyWithCompanion(VehiclesCompanion data) {
    return Vehicle(
      id: data.id.present ? data.id.value : this.id,
      nickname: data.nickname.present ? data.nickname.value : this.nickname,
      make: data.make.present ? data.make.value : this.make,
      model: data.model.present ? data.model.value : this.model,
      modelYear: data.modelYear.present ? data.modelYear.value : this.modelYear,
      displacementCc: data.displacementCc.present
          ? data.displacementCc.value
          : this.displacementCc,
      engineType: data.engineType.present
          ? data.engineType.value
          : this.engineType,
      fuelSystem: data.fuelSystem.present
          ? data.fuelSystem.value
          : this.fuelSystem,
      finalDrive: data.finalDrive.present
          ? data.finalDrive.value
          : this.finalDrive,
      licensePlate: data.licensePlate.present
          ? data.licensePlate.value
          : this.licensePlate,
      vin: data.vin.present ? data.vin.value : this.vin,
      acquiredOn: data.acquiredOn.present
          ? data.acquiredOn.value
          : this.acquiredOn,
      purchasePriceMinor: data.purchasePriceMinor.present
          ? data.purchasePriceMinor.value
          : this.purchasePriceMinor,
      currency: data.currency.present ? data.currency.value : this.currency,
      status: data.status.present ? data.status.value : this.status,
      soldOn: data.soldOn.present ? data.soldOn.value : this.soldOn,
      soldPriceMinor: data.soldPriceMinor.present
          ? data.soldPriceMinor.value
          : this.soldPriceMinor,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Vehicle(')
          ..write('id: $id, ')
          ..write('nickname: $nickname, ')
          ..write('make: $make, ')
          ..write('model: $model, ')
          ..write('modelYear: $modelYear, ')
          ..write('displacementCc: $displacementCc, ')
          ..write('engineType: $engineType, ')
          ..write('fuelSystem: $fuelSystem, ')
          ..write('finalDrive: $finalDrive, ')
          ..write('licensePlate: $licensePlate, ')
          ..write('vin: $vin, ')
          ..write('acquiredOn: $acquiredOn, ')
          ..write('purchasePriceMinor: $purchasePriceMinor, ')
          ..write('currency: $currency, ')
          ..write('status: $status, ')
          ..write('soldOn: $soldOn, ')
          ..write('soldPriceMinor: $soldPriceMinor, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    nickname,
    make,
    model,
    modelYear,
    displacementCc,
    engineType,
    fuelSystem,
    finalDrive,
    licensePlate,
    vin,
    acquiredOn,
    purchasePriceMinor,
    currency,
    status,
    soldOn,
    soldPriceMinor,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Vehicle &&
          other.id == this.id &&
          other.nickname == this.nickname &&
          other.make == this.make &&
          other.model == this.model &&
          other.modelYear == this.modelYear &&
          other.displacementCc == this.displacementCc &&
          other.engineType == this.engineType &&
          other.fuelSystem == this.fuelSystem &&
          other.finalDrive == this.finalDrive &&
          other.licensePlate == this.licensePlate &&
          other.vin == this.vin &&
          other.acquiredOn == this.acquiredOn &&
          other.purchasePriceMinor == this.purchasePriceMinor &&
          other.currency == this.currency &&
          other.status == this.status &&
          other.soldOn == this.soldOn &&
          other.soldPriceMinor == this.soldPriceMinor &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.hlc == this.hlc &&
          other.deviceId == this.deviceId);
}

class VehiclesCompanion extends UpdateCompanion<Vehicle> {
  final Value<String> id;
  final Value<String> nickname;
  final Value<String> make;
  final Value<String> model;
  final Value<int?> modelYear;
  final Value<int?> displacementCc;
  final Value<String?> engineType;
  final Value<String?> fuelSystem;
  final Value<String?> finalDrive;
  final Value<String?> licensePlate;
  final Value<String?> vin;
  final Value<String?> acquiredOn;
  final Value<int?> purchasePriceMinor;
  final Value<String> currency;
  final Value<String> status;
  final Value<String?> soldOn;
  final Value<int?> soldPriceMinor;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> hlc;
  final Value<String> deviceId;
  final Value<int> rowid;
  const VehiclesCompanion({
    this.id = const Value.absent(),
    this.nickname = const Value.absent(),
    this.make = const Value.absent(),
    this.model = const Value.absent(),
    this.modelYear = const Value.absent(),
    this.displacementCc = const Value.absent(),
    this.engineType = const Value.absent(),
    this.fuelSystem = const Value.absent(),
    this.finalDrive = const Value.absent(),
    this.licensePlate = const Value.absent(),
    this.vin = const Value.absent(),
    this.acquiredOn = const Value.absent(),
    this.purchasePriceMinor = const Value.absent(),
    this.currency = const Value.absent(),
    this.status = const Value.absent(),
    this.soldOn = const Value.absent(),
    this.soldPriceMinor = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.hlc = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VehiclesCompanion.insert({
    required String id,
    required String nickname,
    required String make,
    required String model,
    this.modelYear = const Value.absent(),
    this.displacementCc = const Value.absent(),
    this.engineType = const Value.absent(),
    this.fuelSystem = const Value.absent(),
    this.finalDrive = const Value.absent(),
    this.licensePlate = const Value.absent(),
    this.vin = const Value.absent(),
    this.acquiredOn = const Value.absent(),
    this.purchasePriceMinor = const Value.absent(),
    this.currency = const Value.absent(),
    this.status = const Value.absent(),
    this.soldOn = const Value.absent(),
    this.soldPriceMinor = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String hlc,
    required String deviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nickname = Value(nickname),
       make = Value(make),
       model = Value(model),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       hlc = Value(hlc),
       deviceId = Value(deviceId);
  static Insertable<Vehicle> custom({
    Expression<String>? id,
    Expression<String>? nickname,
    Expression<String>? make,
    Expression<String>? model,
    Expression<int>? modelYear,
    Expression<int>? displacementCc,
    Expression<String>? engineType,
    Expression<String>? fuelSystem,
    Expression<String>? finalDrive,
    Expression<String>? licensePlate,
    Expression<String>? vin,
    Expression<String>? acquiredOn,
    Expression<int>? purchasePriceMinor,
    Expression<String>? currency,
    Expression<String>? status,
    Expression<String>? soldOn,
    Expression<int>? soldPriceMinor,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? hlc,
    Expression<String>? deviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nickname != null) 'nickname': nickname,
      if (make != null) 'make': make,
      if (model != null) 'model': model,
      if (modelYear != null) 'model_year': modelYear,
      if (displacementCc != null) 'displacement_cc': displacementCc,
      if (engineType != null) 'engine_type': engineType,
      if (fuelSystem != null) 'fuel_system': fuelSystem,
      if (finalDrive != null) 'final_drive': finalDrive,
      if (licensePlate != null) 'license_plate': licensePlate,
      if (vin != null) 'vin': vin,
      if (acquiredOn != null) 'acquired_on': acquiredOn,
      if (purchasePriceMinor != null)
        'purchase_price_minor': purchasePriceMinor,
      if (currency != null) 'currency': currency,
      if (status != null) 'status': status,
      if (soldOn != null) 'sold_on': soldOn,
      if (soldPriceMinor != null) 'sold_price_minor': soldPriceMinor,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (hlc != null) 'hlc': hlc,
      if (deviceId != null) 'device_id': deviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VehiclesCompanion copyWith({
    Value<String>? id,
    Value<String>? nickname,
    Value<String>? make,
    Value<String>? model,
    Value<int?>? modelYear,
    Value<int?>? displacementCc,
    Value<String?>? engineType,
    Value<String?>? fuelSystem,
    Value<String?>? finalDrive,
    Value<String?>? licensePlate,
    Value<String?>? vin,
    Value<String?>? acquiredOn,
    Value<int?>? purchasePriceMinor,
    Value<String>? currency,
    Value<String>? status,
    Value<String?>? soldOn,
    Value<int?>? soldPriceMinor,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? hlc,
    Value<String>? deviceId,
    Value<int>? rowid,
  }) {
    return VehiclesCompanion(
      id: id ?? this.id,
      nickname: nickname ?? this.nickname,
      make: make ?? this.make,
      model: model ?? this.model,
      modelYear: modelYear ?? this.modelYear,
      displacementCc: displacementCc ?? this.displacementCc,
      engineType: engineType ?? this.engineType,
      fuelSystem: fuelSystem ?? this.fuelSystem,
      finalDrive: finalDrive ?? this.finalDrive,
      licensePlate: licensePlate ?? this.licensePlate,
      vin: vin ?? this.vin,
      acquiredOn: acquiredOn ?? this.acquiredOn,
      purchasePriceMinor: purchasePriceMinor ?? this.purchasePriceMinor,
      currency: currency ?? this.currency,
      status: status ?? this.status,
      soldOn: soldOn ?? this.soldOn,
      soldPriceMinor: soldPriceMinor ?? this.soldPriceMinor,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      hlc: hlc ?? this.hlc,
      deviceId: deviceId ?? this.deviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nickname.present) {
      map['nickname'] = Variable<String>(nickname.value);
    }
    if (make.present) {
      map['make'] = Variable<String>(make.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (modelYear.present) {
      map['model_year'] = Variable<int>(modelYear.value);
    }
    if (displacementCc.present) {
      map['displacement_cc'] = Variable<int>(displacementCc.value);
    }
    if (engineType.present) {
      map['engine_type'] = Variable<String>(engineType.value);
    }
    if (fuelSystem.present) {
      map['fuel_system'] = Variable<String>(fuelSystem.value);
    }
    if (finalDrive.present) {
      map['final_drive'] = Variable<String>(finalDrive.value);
    }
    if (licensePlate.present) {
      map['license_plate'] = Variable<String>(licensePlate.value);
    }
    if (vin.present) {
      map['vin'] = Variable<String>(vin.value);
    }
    if (acquiredOn.present) {
      map['acquired_on'] = Variable<String>(acquiredOn.value);
    }
    if (purchasePriceMinor.present) {
      map['purchase_price_minor'] = Variable<int>(purchasePriceMinor.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (soldOn.present) {
      map['sold_on'] = Variable<String>(soldOn.value);
    }
    if (soldPriceMinor.present) {
      map['sold_price_minor'] = Variable<int>(soldPriceMinor.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VehiclesCompanion(')
          ..write('id: $id, ')
          ..write('nickname: $nickname, ')
          ..write('make: $make, ')
          ..write('model: $model, ')
          ..write('modelYear: $modelYear, ')
          ..write('displacementCc: $displacementCc, ')
          ..write('engineType: $engineType, ')
          ..write('fuelSystem: $fuelSystem, ')
          ..write('finalDrive: $finalDrive, ')
          ..write('licensePlate: $licensePlate, ')
          ..write('vin: $vin, ')
          ..write('acquiredOn: $acquiredOn, ')
          ..write('purchasePriceMinor: $purchasePriceMinor, ')
          ..write('currency: $currency, ')
          ..write('status: $status, ')
          ..write('soldOn: $soldOn, ')
          ..write('soldPriceMinor: $soldPriceMinor, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class OdometerSegments extends Table
    with TableInfo<OdometerSegments, OdometerSegment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  OdometerSegments(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY',
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES vehicles(id)',
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (seq >= 1)',
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (reason IN (\'initial\', \'cluster_replaced\', \'rollover\', \'reset\', \'correction\'))',
  );
  static const VerificationMeta _startedOnMeta = const VerificationMeta(
    'startedOn',
  );
  late final GeneratedColumn<String> startedOn = GeneratedColumn<String>(
    'started_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (started_on IS date(started_on))',
  );
  static const VerificationMeta _startReadingMMeta = const VerificationMeta(
    'startReadingM',
  );
  late final GeneratedColumn<int> startReadingM = GeneratedColumn<int>(
    'start_reading_m',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (start_reading_m >= 0)',
  );
  static const VerificationMeta _endReadingMMeta = const VerificationMeta(
    'endReadingM',
  );
  late final GeneratedColumn<int> endReadingM = GeneratedColumn<int>(
    'end_reading_m',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _openingTotalMMeta = const VerificationMeta(
    'openingTotalM',
  );
  late final GeneratedColumn<int> openingTotalM = GeneratedColumn<int>(
    'opening_total_m',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _gapMMeta = const VerificationMeta('gapM');
  late final GeneratedColumn<int> gapM = GeneratedColumn<int>(
    'gap_m',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (gap_m >= 0)',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _gapStatusMeta = const VerificationMeta(
    'gapStatus',
  );
  late final GeneratedColumn<String> gapStatus = GeneratedColumn<String>(
    'gap_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT \'none\' CHECK (gap_status IN (\'none\', \'estimated\', \'unknown\'))',
    defaultValue: const CustomExpression('\'none\''),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    seq,
    reason,
    startedOn,
    startReadingM,
    endReadingM,
    openingTotalM,
    gapM,
    gapStatus,
    note,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'odometer_segments';
  @override
  VerificationContext validateIntegrity(
    Insertable<OdometerSegment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('started_on')) {
      context.handle(
        _startedOnMeta,
        startedOn.isAcceptableOrUnknown(data['started_on']!, _startedOnMeta),
      );
    } else if (isInserting) {
      context.missing(_startedOnMeta);
    }
    if (data.containsKey('start_reading_m')) {
      context.handle(
        _startReadingMMeta,
        startReadingM.isAcceptableOrUnknown(
          data['start_reading_m']!,
          _startReadingMMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startReadingMMeta);
    }
    if (data.containsKey('end_reading_m')) {
      context.handle(
        _endReadingMMeta,
        endReadingM.isAcceptableOrUnknown(
          data['end_reading_m']!,
          _endReadingMMeta,
        ),
      );
    }
    if (data.containsKey('opening_total_m')) {
      context.handle(
        _openingTotalMMeta,
        openingTotalM.isAcceptableOrUnknown(
          data['opening_total_m']!,
          _openingTotalMMeta,
        ),
      );
    }
    if (data.containsKey('gap_m')) {
      context.handle(
        _gapMMeta,
        gapM.isAcceptableOrUnknown(data['gap_m']!, _gapMMeta),
      );
    }
    if (data.containsKey('gap_status')) {
      context.handle(
        _gapStatusMeta,
        gapStatus.isAcceptableOrUnknown(data['gap_status']!, _gapStatusMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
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
    if (data.containsKey('hlc')) {
      context.handle(
        _hlcMeta,
        hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta),
      );
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OdometerSegment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OdometerSegment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      startedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}started_on'],
      )!,
      startReadingM: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_reading_m'],
      )!,
      endReadingM: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_reading_m'],
      ),
      openingTotalM: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opening_total_m'],
      ),
      gapM: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gap_m'],
      )!,
      gapStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gap_status'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      hlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hlc'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
    );
  }

  @override
  OdometerSegments createAlias(String alias) {
    return OdometerSegments(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'CHECK (end_reading_m IS NULL OR end_reading_m >= start_reading_m)',
    'CHECK ((seq = 1) = (opening_total_m IS NOT NULL))',
    'CHECK (gap_status <> \'unknown\' OR gap_m = 0)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class OdometerSegment extends DataClass implements Insertable<OdometerSegment> {
  final String id;
  final String vehicleId;
  final int seq;
  final String reason;
  final String startedOn;
  final int startReadingM;
  final int? endReadingM;

  /// última lectura del tablero retirado
  final int? openingTotalM;

  /// solo seq = 1: distancia real al empezar
  final int gapM;

  /// distancia rodada sin tablero ANTES de este tramo
  final String gapStatus;
  final String? note;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String hlc;
  final String deviceId;
  const OdometerSegment({
    required this.id,
    required this.vehicleId,
    required this.seq,
    required this.reason,
    required this.startedOn,
    required this.startReadingM,
    this.endReadingM,
    this.openingTotalM,
    required this.gapM,
    required this.gapStatus,
    this.note,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.hlc,
    required this.deviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['seq'] = Variable<int>(seq);
    map['reason'] = Variable<String>(reason);
    map['started_on'] = Variable<String>(startedOn);
    map['start_reading_m'] = Variable<int>(startReadingM);
    if (!nullToAbsent || endReadingM != null) {
      map['end_reading_m'] = Variable<int>(endReadingM);
    }
    if (!nullToAbsent || openingTotalM != null) {
      map['opening_total_m'] = Variable<int>(openingTotalM);
    }
    map['gap_m'] = Variable<int>(gapM);
    map['gap_status'] = Variable<String>(gapStatus);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['hlc'] = Variable<String>(hlc);
    map['device_id'] = Variable<String>(deviceId);
    return map;
  }

  OdometerSegmentsCompanion toCompanion(bool nullToAbsent) {
    return OdometerSegmentsCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      seq: Value(seq),
      reason: Value(reason),
      startedOn: Value(startedOn),
      startReadingM: Value(startReadingM),
      endReadingM: endReadingM == null && nullToAbsent
          ? const Value.absent()
          : Value(endReadingM),
      openingTotalM: openingTotalM == null && nullToAbsent
          ? const Value.absent()
          : Value(openingTotalM),
      gapM: Value(gapM),
      gapStatus: Value(gapStatus),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      hlc: Value(hlc),
      deviceId: Value(deviceId),
    );
  }

  factory OdometerSegment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OdometerSegment(
      id: serializer.fromJson<String>(json['id']),
      vehicleId: serializer.fromJson<String>(json['vehicle_id']),
      seq: serializer.fromJson<int>(json['seq']),
      reason: serializer.fromJson<String>(json['reason']),
      startedOn: serializer.fromJson<String>(json['started_on']),
      startReadingM: serializer.fromJson<int>(json['start_reading_m']),
      endReadingM: serializer.fromJson<int?>(json['end_reading_m']),
      openingTotalM: serializer.fromJson<int?>(json['opening_total_m']),
      gapM: serializer.fromJson<int>(json['gap_m']),
      gapStatus: serializer.fromJson<String>(json['gap_status']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      deletedAt: serializer.fromJson<int?>(json['deleted_at']),
      hlc: serializer.fromJson<String>(json['hlc']),
      deviceId: serializer.fromJson<String>(json['device_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vehicle_id': serializer.toJson<String>(vehicleId),
      'seq': serializer.toJson<int>(seq),
      'reason': serializer.toJson<String>(reason),
      'started_on': serializer.toJson<String>(startedOn),
      'start_reading_m': serializer.toJson<int>(startReadingM),
      'end_reading_m': serializer.toJson<int?>(endReadingM),
      'opening_total_m': serializer.toJson<int?>(openingTotalM),
      'gap_m': serializer.toJson<int>(gapM),
      'gap_status': serializer.toJson<String>(gapStatus),
      'note': serializer.toJson<String?>(note),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'deleted_at': serializer.toJson<int?>(deletedAt),
      'hlc': serializer.toJson<String>(hlc),
      'device_id': serializer.toJson<String>(deviceId),
    };
  }

  OdometerSegment copyWith({
    String? id,
    String? vehicleId,
    int? seq,
    String? reason,
    String? startedOn,
    int? startReadingM,
    Value<int?> endReadingM = const Value.absent(),
    Value<int?> openingTotalM = const Value.absent(),
    int? gapM,
    String? gapStatus,
    Value<String?> note = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? hlc,
    String? deviceId,
  }) => OdometerSegment(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    seq: seq ?? this.seq,
    reason: reason ?? this.reason,
    startedOn: startedOn ?? this.startedOn,
    startReadingM: startReadingM ?? this.startReadingM,
    endReadingM: endReadingM.present ? endReadingM.value : this.endReadingM,
    openingTotalM: openingTotalM.present
        ? openingTotalM.value
        : this.openingTotalM,
    gapM: gapM ?? this.gapM,
    gapStatus: gapStatus ?? this.gapStatus,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    hlc: hlc ?? this.hlc,
    deviceId: deviceId ?? this.deviceId,
  );
  OdometerSegment copyWithCompanion(OdometerSegmentsCompanion data) {
    return OdometerSegment(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      seq: data.seq.present ? data.seq.value : this.seq,
      reason: data.reason.present ? data.reason.value : this.reason,
      startedOn: data.startedOn.present ? data.startedOn.value : this.startedOn,
      startReadingM: data.startReadingM.present
          ? data.startReadingM.value
          : this.startReadingM,
      endReadingM: data.endReadingM.present
          ? data.endReadingM.value
          : this.endReadingM,
      openingTotalM: data.openingTotalM.present
          ? data.openingTotalM.value
          : this.openingTotalM,
      gapM: data.gapM.present ? data.gapM.value : this.gapM,
      gapStatus: data.gapStatus.present ? data.gapStatus.value : this.gapStatus,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OdometerSegment(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('seq: $seq, ')
          ..write('reason: $reason, ')
          ..write('startedOn: $startedOn, ')
          ..write('startReadingM: $startReadingM, ')
          ..write('endReadingM: $endReadingM, ')
          ..write('openingTotalM: $openingTotalM, ')
          ..write('gapM: $gapM, ')
          ..write('gapStatus: $gapStatus, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    seq,
    reason,
    startedOn,
    startReadingM,
    endReadingM,
    openingTotalM,
    gapM,
    gapStatus,
    note,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OdometerSegment &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.seq == this.seq &&
          other.reason == this.reason &&
          other.startedOn == this.startedOn &&
          other.startReadingM == this.startReadingM &&
          other.endReadingM == this.endReadingM &&
          other.openingTotalM == this.openingTotalM &&
          other.gapM == this.gapM &&
          other.gapStatus == this.gapStatus &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.hlc == this.hlc &&
          other.deviceId == this.deviceId);
}

class OdometerSegmentsCompanion extends UpdateCompanion<OdometerSegment> {
  final Value<String> id;
  final Value<String> vehicleId;
  final Value<int> seq;
  final Value<String> reason;
  final Value<String> startedOn;
  final Value<int> startReadingM;
  final Value<int?> endReadingM;
  final Value<int?> openingTotalM;
  final Value<int> gapM;
  final Value<String> gapStatus;
  final Value<String?> note;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> hlc;
  final Value<String> deviceId;
  final Value<int> rowid;
  const OdometerSegmentsCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.seq = const Value.absent(),
    this.reason = const Value.absent(),
    this.startedOn = const Value.absent(),
    this.startReadingM = const Value.absent(),
    this.endReadingM = const Value.absent(),
    this.openingTotalM = const Value.absent(),
    this.gapM = const Value.absent(),
    this.gapStatus = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.hlc = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OdometerSegmentsCompanion.insert({
    required String id,
    required String vehicleId,
    required int seq,
    required String reason,
    required String startedOn,
    required int startReadingM,
    this.endReadingM = const Value.absent(),
    this.openingTotalM = const Value.absent(),
    this.gapM = const Value.absent(),
    this.gapStatus = const Value.absent(),
    this.note = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String hlc,
    required String deviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       vehicleId = Value(vehicleId),
       seq = Value(seq),
       reason = Value(reason),
       startedOn = Value(startedOn),
       startReadingM = Value(startReadingM),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       hlc = Value(hlc),
       deviceId = Value(deviceId);
  static Insertable<OdometerSegment> custom({
    Expression<String>? id,
    Expression<String>? vehicleId,
    Expression<int>? seq,
    Expression<String>? reason,
    Expression<String>? startedOn,
    Expression<int>? startReadingM,
    Expression<int>? endReadingM,
    Expression<int>? openingTotalM,
    Expression<int>? gapM,
    Expression<String>? gapStatus,
    Expression<String>? note,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? hlc,
    Expression<String>? deviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (seq != null) 'seq': seq,
      if (reason != null) 'reason': reason,
      if (startedOn != null) 'started_on': startedOn,
      if (startReadingM != null) 'start_reading_m': startReadingM,
      if (endReadingM != null) 'end_reading_m': endReadingM,
      if (openingTotalM != null) 'opening_total_m': openingTotalM,
      if (gapM != null) 'gap_m': gapM,
      if (gapStatus != null) 'gap_status': gapStatus,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (hlc != null) 'hlc': hlc,
      if (deviceId != null) 'device_id': deviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OdometerSegmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? vehicleId,
    Value<int>? seq,
    Value<String>? reason,
    Value<String>? startedOn,
    Value<int>? startReadingM,
    Value<int?>? endReadingM,
    Value<int?>? openingTotalM,
    Value<int>? gapM,
    Value<String>? gapStatus,
    Value<String?>? note,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? hlc,
    Value<String>? deviceId,
    Value<int>? rowid,
  }) {
    return OdometerSegmentsCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      seq: seq ?? this.seq,
      reason: reason ?? this.reason,
      startedOn: startedOn ?? this.startedOn,
      startReadingM: startReadingM ?? this.startReadingM,
      endReadingM: endReadingM ?? this.endReadingM,
      openingTotalM: openingTotalM ?? this.openingTotalM,
      gapM: gapM ?? this.gapM,
      gapStatus: gapStatus ?? this.gapStatus,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      hlc: hlc ?? this.hlc,
      deviceId: deviceId ?? this.deviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (startedOn.present) {
      map['started_on'] = Variable<String>(startedOn.value);
    }
    if (startReadingM.present) {
      map['start_reading_m'] = Variable<int>(startReadingM.value);
    }
    if (endReadingM.present) {
      map['end_reading_m'] = Variable<int>(endReadingM.value);
    }
    if (openingTotalM.present) {
      map['opening_total_m'] = Variable<int>(openingTotalM.value);
    }
    if (gapM.present) {
      map['gap_m'] = Variable<int>(gapM.value);
    }
    if (gapStatus.present) {
      map['gap_status'] = Variable<String>(gapStatus.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OdometerSegmentsCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('seq: $seq, ')
          ..write('reason: $reason, ')
          ..write('startedOn: $startedOn, ')
          ..write('startReadingM: $startReadingM, ')
          ..write('endReadingM: $endReadingM, ')
          ..write('openingTotalM: $openingTotalM, ')
          ..write('gapM: $gapM, ')
          ..write('gapStatus: $gapStatus, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class VSegmentBaseData extends DataClass {
  final String segmentId;
  final String vehicleId;
  final int seq;
  final int startReadingM;
  final int? baseTotalM;
  const VSegmentBaseData({
    required this.segmentId,
    required this.vehicleId,
    required this.seq,
    required this.startReadingM,
    this.baseTotalM,
  });
  factory VSegmentBaseData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VSegmentBaseData(
      segmentId: serializer.fromJson<String>(json['segment_id']),
      vehicleId: serializer.fromJson<String>(json['vehicle_id']),
      seq: serializer.fromJson<int>(json['seq']),
      startReadingM: serializer.fromJson<int>(json['start_reading_m']),
      baseTotalM: serializer.fromJson<int?>(json['base_total_m']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'segment_id': serializer.toJson<String>(segmentId),
      'vehicle_id': serializer.toJson<String>(vehicleId),
      'seq': serializer.toJson<int>(seq),
      'start_reading_m': serializer.toJson<int>(startReadingM),
      'base_total_m': serializer.toJson<int?>(baseTotalM),
    };
  }

  VSegmentBaseData copyWith({
    String? segmentId,
    String? vehicleId,
    int? seq,
    int? startReadingM,
    Value<int?> baseTotalM = const Value.absent(),
  }) => VSegmentBaseData(
    segmentId: segmentId ?? this.segmentId,
    vehicleId: vehicleId ?? this.vehicleId,
    seq: seq ?? this.seq,
    startReadingM: startReadingM ?? this.startReadingM,
    baseTotalM: baseTotalM.present ? baseTotalM.value : this.baseTotalM,
  );
  @override
  String toString() {
    return (StringBuffer('VSegmentBaseData(')
          ..write('segmentId: $segmentId, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('seq: $seq, ')
          ..write('startReadingM: $startReadingM, ')
          ..write('baseTotalM: $baseTotalM')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(segmentId, vehicleId, seq, startReadingM, baseTotalM);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VSegmentBaseData &&
          other.segmentId == this.segmentId &&
          other.vehicleId == this.vehicleId &&
          other.seq == this.seq &&
          other.startReadingM == this.startReadingM &&
          other.baseTotalM == this.baseTotalM);
}

class VSegmentBase extends ViewInfo<VSegmentBase, VSegmentBaseData>
    implements HasResultSet {
  final String? _alias;
  @override
  final _$BaseRodaje attachedDatabase;
  VSegmentBase(this.attachedDatabase, [this._alias]);
  @override
  List<GeneratedColumn> get $columns => [
    segmentId,
    vehicleId,
    seq,
    startReadingM,
    baseTotalM,
  ];
  @override
  String get aliasedName => _alias ?? entityName;
  @override
  String get entityName => 'v_segment_base';
  @override
  Map<SqlDialect, String> get createViewStatements => {
    SqlDialect.sqlite:
        'CREATE VIEW v_segment_base AS SELECT id AS segment_id, vehicle_id, seq, start_reading_m, SUM(COALESCE(opening_total_m, 0) + gap_m) OVER (PARTITION BY vehicle_id ORDER BY seq) + COALESCE(SUM(end_reading_m - start_reading_m) OVER (PARTITION BY vehicle_id ORDER BY seq ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING EXCLUDE NO OTHERS), 0) AS base_total_m FROM odometer_segments WHERE deleted_at IS NULL',
  };
  @override
  VSegmentBase get asDslTable => this;
  @override
  VSegmentBaseData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VSegmentBaseData(
      segmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}segment_id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      startReadingM: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_reading_m'],
      )!,
      baseTotalM: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_total_m'],
      ),
    );
  }

  late final GeneratedColumn<String> segmentId = GeneratedColumn<String>(
    'segment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
  );
  late final GeneratedColumn<int> startReadingM = GeneratedColumn<int>(
    'start_reading_m',
    aliasedName,
    false,
    type: DriftSqlType.int,
  );
  late final GeneratedColumn<int> baseTotalM = GeneratedColumn<int>(
    'base_total_m',
    aliasedName,
    true,
    type: DriftSqlType.int,
  );
  @override
  VSegmentBase createAlias(String alias) {
    return VSegmentBase(attachedDatabase, alias);
  }

  @override
  Query? get query => null;
  @override
  Set<String> get readTables => const {'odometer_segments', 'vehicles'};
}

class Places extends Table with TableInfo<Places, Place> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Places(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (kind IN (\'fuel_station\', \'workshop\', \'store\', \'other\'))',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
    'city',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    name,
    city,
    address,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'places';
  @override
  VerificationContext validateIntegrity(
    Insertable<Place> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('city')) {
      context.handle(
        _cityMeta,
        city.isAcceptableOrUnknown(data['city']!, _cityMeta),
      );
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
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
    if (data.containsKey('hlc')) {
      context.handle(
        _hlcMeta,
        hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta),
      );
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Place map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Place(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      city: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city'],
      ),
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      hlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hlc'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
    );
  }

  @override
  Places createAlias(String alias) {
    return Places(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class Place extends DataClass implements Insertable<Place> {
  final String id;
  final String kind;
  final String name;
  final String? city;
  final String? address;

  /// SENSIBLE
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String hlc;
  final String deviceId;
  const Place({
    required this.id,
    required this.kind,
    required this.name,
    this.city,
    this.address,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.hlc,
    required this.deviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || city != null) {
      map['city'] = Variable<String>(city);
    }
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['hlc'] = Variable<String>(hlc);
    map['device_id'] = Variable<String>(deviceId);
    return map;
  }

  PlacesCompanion toCompanion(bool nullToAbsent) {
    return PlacesCompanion(
      id: Value(id),
      kind: Value(kind),
      name: Value(name),
      city: city == null && nullToAbsent ? const Value.absent() : Value(city),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      hlc: Value(hlc),
      deviceId: Value(deviceId),
    );
  }

  factory Place.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Place(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      name: serializer.fromJson<String>(json['name']),
      city: serializer.fromJson<String?>(json['city']),
      address: serializer.fromJson<String?>(json['address']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      deletedAt: serializer.fromJson<int?>(json['deleted_at']),
      hlc: serializer.fromJson<String>(json['hlc']),
      deviceId: serializer.fromJson<String>(json['device_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'name': serializer.toJson<String>(name),
      'city': serializer.toJson<String?>(city),
      'address': serializer.toJson<String?>(address),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'deleted_at': serializer.toJson<int?>(deletedAt),
      'hlc': serializer.toJson<String>(hlc),
      'device_id': serializer.toJson<String>(deviceId),
    };
  }

  Place copyWith({
    String? id,
    String? kind,
    String? name,
    Value<String?> city = const Value.absent(),
    Value<String?> address = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? hlc,
    String? deviceId,
  }) => Place(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    city: city.present ? city.value : this.city,
    address: address.present ? address.value : this.address,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    hlc: hlc ?? this.hlc,
    deviceId: deviceId ?? this.deviceId,
  );
  Place copyWithCompanion(PlacesCompanion data) {
    return Place(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      city: data.city.present ? data.city.value : this.city,
      address: data.address.present ? data.address.value : this.address,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Place(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('city: $city, ')
          ..write('address: $address, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    name,
    city,
    address,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Place &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.city == this.city &&
          other.address == this.address &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.hlc == this.hlc &&
          other.deviceId == this.deviceId);
}

class PlacesCompanion extends UpdateCompanion<Place> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> name;
  final Value<String?> city;
  final Value<String?> address;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> hlc;
  final Value<String> deviceId;
  final Value<int> rowid;
  const PlacesCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.city = const Value.absent(),
    this.address = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.hlc = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlacesCompanion.insert({
    required String id,
    required String kind,
    required String name,
    this.city = const Value.absent(),
    this.address = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String hlc,
    required String deviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       hlc = Value(hlc),
       deviceId = Value(deviceId);
  static Insertable<Place> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? name,
    Expression<String>? city,
    Expression<String>? address,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? hlc,
    Expression<String>? deviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (city != null) 'city': city,
      if (address != null) 'address': address,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (hlc != null) 'hlc': hlc,
      if (deviceId != null) 'device_id': deviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlacesCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? name,
    Value<String?>? city,
    Value<String?>? address,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? hlc,
    Value<String>? deviceId,
    Value<int>? rowid,
  }) {
    return PlacesCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      city: city ?? this.city,
      address: address ?? this.address,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      hlc: hlc ?? this.hlc,
      deviceId: deviceId ?? this.deviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlacesCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('city: $city, ')
          ..write('address: $address, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Entries extends Table with TableInfo<Entries, Entry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Entries(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY',
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES vehicles(id)',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (kind IN (\'fuel\', \'maintenance\', \'additive\', \'wash\', \'expense\', \'incident\', \'reading\'))',
  );
  static const VerificationMeta _occurredOnMeta = const VerificationMeta(
    'occurredOn',
  );
  late final GeneratedColumn<String> occurredOn = GeneratedColumn<String>(
    'occurred_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (occurred_on IS date(occurred_on))',
  );
  static const VerificationMeta _occurredMinMeta = const VerificationMeta(
    'occurredMin',
  );
  late final GeneratedColumn<int> occurredMin = GeneratedColumn<int>(
    'occurred_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (occurred_min BETWEEN 0 AND 1439)',
  );
  static const VerificationMeta _daySeqMeta = const VerificationMeta('daySeq');
  late final GeneratedColumn<int> daySeq = GeneratedColumn<int>(
    'day_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _segmentIdMeta = const VerificationMeta(
    'segmentId',
  );
  late final GeneratedColumn<String> segmentId = GeneratedColumn<String>(
    'segment_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES odometer_segments(id)',
  );
  static const VerificationMeta _odometerMMeta = const VerificationMeta(
    'odometerM',
  );
  late final GeneratedColumn<int> odometerM = GeneratedColumn<int>(
    'odometer_m',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (odometer_m >= 0)',
  );
  static const VerificationMeta _placeIdMeta = const VerificationMeta(
    'placeId',
  );
  late final GeneratedColumn<String> placeId = GeneratedColumn<String>(
    'place_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES places(id)',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _noteIsPrivateMeta = const VerificationMeta(
    'noteIsPrivate',
  );
  late final GeneratedColumn<int> noteIsPrivate = GeneratedColumn<int>(
    'note_is_private',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1 CHECK (note_is_private IN (0, 1))',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _reviewJsonMeta = const VerificationMeta(
    'reviewJson',
  );
  late final GeneratedColumn<String> reviewJson = GeneratedColumn<String>(
    'review_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (json_valid(review_json))',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    kind,
    occurredOn,
    occurredMin,
    daySeq,
    segmentId,
    odometerM,
    placeId,
    title,
    note,
    noteIsPrivate,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
    reviewJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<Entry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('occurred_on')) {
      context.handle(
        _occurredOnMeta,
        occurredOn.isAcceptableOrUnknown(data['occurred_on']!, _occurredOnMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredOnMeta);
    }
    if (data.containsKey('occurred_min')) {
      context.handle(
        _occurredMinMeta,
        occurredMin.isAcceptableOrUnknown(
          data['occurred_min']!,
          _occurredMinMeta,
        ),
      );
    }
    if (data.containsKey('day_seq')) {
      context.handle(
        _daySeqMeta,
        daySeq.isAcceptableOrUnknown(data['day_seq']!, _daySeqMeta),
      );
    }
    if (data.containsKey('segment_id')) {
      context.handle(
        _segmentIdMeta,
        segmentId.isAcceptableOrUnknown(data['segment_id']!, _segmentIdMeta),
      );
    }
    if (data.containsKey('odometer_m')) {
      context.handle(
        _odometerMMeta,
        odometerM.isAcceptableOrUnknown(data['odometer_m']!, _odometerMMeta),
      );
    }
    if (data.containsKey('place_id')) {
      context.handle(
        _placeIdMeta,
        placeId.isAcceptableOrUnknown(data['place_id']!, _placeIdMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('note_is_private')) {
      context.handle(
        _noteIsPrivateMeta,
        noteIsPrivate.isAcceptableOrUnknown(
          data['note_is_private']!,
          _noteIsPrivateMeta,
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
    if (data.containsKey('hlc')) {
      context.handle(
        _hlcMeta,
        hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta),
      );
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('review_json')) {
      context.handle(
        _reviewJsonMeta,
        reviewJson.isAcceptableOrUnknown(data['review_json']!, _reviewJsonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Entry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Entry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      occurredOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_on'],
      )!,
      occurredMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_min'],
      ),
      daySeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_seq'],
      )!,
      segmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}segment_id'],
      ),
      odometerM: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}odometer_m'],
      ),
      placeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      noteIsPrivate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}note_is_private'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      hlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hlc'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      reviewJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}review_json'],
      ),
    );
  }

  @override
  Entries createAlias(String alias) {
    return Entries(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'CHECK ((odometer_m IS NULL) = (segment_id IS NULL))',
    'CHECK (kind <> \'reading\' OR odometer_m IS NOT NULL)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Entry extends DataClass implements Insertable<Entry> {
  final String id;
  final String vehicleId;
  final String kind;
  final String occurredOn;
  final int? occurredMin;

  /// hora opcional, minutos del día
  final int daySeq;

  /// orden explícito dentro del mismo día
  final String? segmentId;
  final int? odometerM;

  /// lectura cruda del tablero
  final String? placeId;
  final String? title;
  final String? note;
  final int noteIsPrivate;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String hlc;
  final String deviceId;
  final String? reviewJson;
  const Entry({
    required this.id,
    required this.vehicleId,
    required this.kind,
    required this.occurredOn,
    this.occurredMin,
    required this.daySeq,
    this.segmentId,
    this.odometerM,
    this.placeId,
    this.title,
    this.note,
    required this.noteIsPrivate,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.hlc,
    required this.deviceId,
    this.reviewJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['kind'] = Variable<String>(kind);
    map['occurred_on'] = Variable<String>(occurredOn);
    if (!nullToAbsent || occurredMin != null) {
      map['occurred_min'] = Variable<int>(occurredMin);
    }
    map['day_seq'] = Variable<int>(daySeq);
    if (!nullToAbsent || segmentId != null) {
      map['segment_id'] = Variable<String>(segmentId);
    }
    if (!nullToAbsent || odometerM != null) {
      map['odometer_m'] = Variable<int>(odometerM);
    }
    if (!nullToAbsent || placeId != null) {
      map['place_id'] = Variable<String>(placeId);
    }
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['note_is_private'] = Variable<int>(noteIsPrivate);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['hlc'] = Variable<String>(hlc);
    map['device_id'] = Variable<String>(deviceId);
    if (!nullToAbsent || reviewJson != null) {
      map['review_json'] = Variable<String>(reviewJson);
    }
    return map;
  }

  EntriesCompanion toCompanion(bool nullToAbsent) {
    return EntriesCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      kind: Value(kind),
      occurredOn: Value(occurredOn),
      occurredMin: occurredMin == null && nullToAbsent
          ? const Value.absent()
          : Value(occurredMin),
      daySeq: Value(daySeq),
      segmentId: segmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(segmentId),
      odometerM: odometerM == null && nullToAbsent
          ? const Value.absent()
          : Value(odometerM),
      placeId: placeId == null && nullToAbsent
          ? const Value.absent()
          : Value(placeId),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      noteIsPrivate: Value(noteIsPrivate),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      hlc: Value(hlc),
      deviceId: Value(deviceId),
      reviewJson: reviewJson == null && nullToAbsent
          ? const Value.absent()
          : Value(reviewJson),
    );
  }

  factory Entry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Entry(
      id: serializer.fromJson<String>(json['id']),
      vehicleId: serializer.fromJson<String>(json['vehicle_id']),
      kind: serializer.fromJson<String>(json['kind']),
      occurredOn: serializer.fromJson<String>(json['occurred_on']),
      occurredMin: serializer.fromJson<int?>(json['occurred_min']),
      daySeq: serializer.fromJson<int>(json['day_seq']),
      segmentId: serializer.fromJson<String?>(json['segment_id']),
      odometerM: serializer.fromJson<int?>(json['odometer_m']),
      placeId: serializer.fromJson<String?>(json['place_id']),
      title: serializer.fromJson<String?>(json['title']),
      note: serializer.fromJson<String?>(json['note']),
      noteIsPrivate: serializer.fromJson<int>(json['note_is_private']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      deletedAt: serializer.fromJson<int?>(json['deleted_at']),
      hlc: serializer.fromJson<String>(json['hlc']),
      deviceId: serializer.fromJson<String>(json['device_id']),
      reviewJson: serializer.fromJson<String?>(json['review_json']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vehicle_id': serializer.toJson<String>(vehicleId),
      'kind': serializer.toJson<String>(kind),
      'occurred_on': serializer.toJson<String>(occurredOn),
      'occurred_min': serializer.toJson<int?>(occurredMin),
      'day_seq': serializer.toJson<int>(daySeq),
      'segment_id': serializer.toJson<String?>(segmentId),
      'odometer_m': serializer.toJson<int?>(odometerM),
      'place_id': serializer.toJson<String?>(placeId),
      'title': serializer.toJson<String?>(title),
      'note': serializer.toJson<String?>(note),
      'note_is_private': serializer.toJson<int>(noteIsPrivate),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'deleted_at': serializer.toJson<int?>(deletedAt),
      'hlc': serializer.toJson<String>(hlc),
      'device_id': serializer.toJson<String>(deviceId),
      'review_json': serializer.toJson<String?>(reviewJson),
    };
  }

  Entry copyWith({
    String? id,
    String? vehicleId,
    String? kind,
    String? occurredOn,
    Value<int?> occurredMin = const Value.absent(),
    int? daySeq,
    Value<String?> segmentId = const Value.absent(),
    Value<int?> odometerM = const Value.absent(),
    Value<String?> placeId = const Value.absent(),
    Value<String?> title = const Value.absent(),
    Value<String?> note = const Value.absent(),
    int? noteIsPrivate,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? hlc,
    String? deviceId,
    Value<String?> reviewJson = const Value.absent(),
  }) => Entry(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    kind: kind ?? this.kind,
    occurredOn: occurredOn ?? this.occurredOn,
    occurredMin: occurredMin.present ? occurredMin.value : this.occurredMin,
    daySeq: daySeq ?? this.daySeq,
    segmentId: segmentId.present ? segmentId.value : this.segmentId,
    odometerM: odometerM.present ? odometerM.value : this.odometerM,
    placeId: placeId.present ? placeId.value : this.placeId,
    title: title.present ? title.value : this.title,
    note: note.present ? note.value : this.note,
    noteIsPrivate: noteIsPrivate ?? this.noteIsPrivate,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    hlc: hlc ?? this.hlc,
    deviceId: deviceId ?? this.deviceId,
    reviewJson: reviewJson.present ? reviewJson.value : this.reviewJson,
  );
  Entry copyWithCompanion(EntriesCompanion data) {
    return Entry(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      kind: data.kind.present ? data.kind.value : this.kind,
      occurredOn: data.occurredOn.present
          ? data.occurredOn.value
          : this.occurredOn,
      occurredMin: data.occurredMin.present
          ? data.occurredMin.value
          : this.occurredMin,
      daySeq: data.daySeq.present ? data.daySeq.value : this.daySeq,
      segmentId: data.segmentId.present ? data.segmentId.value : this.segmentId,
      odometerM: data.odometerM.present ? data.odometerM.value : this.odometerM,
      placeId: data.placeId.present ? data.placeId.value : this.placeId,
      title: data.title.present ? data.title.value : this.title,
      note: data.note.present ? data.note.value : this.note,
      noteIsPrivate: data.noteIsPrivate.present
          ? data.noteIsPrivate.value
          : this.noteIsPrivate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      reviewJson: data.reviewJson.present
          ? data.reviewJson.value
          : this.reviewJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Entry(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('kind: $kind, ')
          ..write('occurredOn: $occurredOn, ')
          ..write('occurredMin: $occurredMin, ')
          ..write('daySeq: $daySeq, ')
          ..write('segmentId: $segmentId, ')
          ..write('odometerM: $odometerM, ')
          ..write('placeId: $placeId, ')
          ..write('title: $title, ')
          ..write('note: $note, ')
          ..write('noteIsPrivate: $noteIsPrivate, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId, ')
          ..write('reviewJson: $reviewJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    kind,
    occurredOn,
    occurredMin,
    daySeq,
    segmentId,
    odometerM,
    placeId,
    title,
    note,
    noteIsPrivate,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
    reviewJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Entry &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.kind == this.kind &&
          other.occurredOn == this.occurredOn &&
          other.occurredMin == this.occurredMin &&
          other.daySeq == this.daySeq &&
          other.segmentId == this.segmentId &&
          other.odometerM == this.odometerM &&
          other.placeId == this.placeId &&
          other.title == this.title &&
          other.note == this.note &&
          other.noteIsPrivate == this.noteIsPrivate &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.hlc == this.hlc &&
          other.deviceId == this.deviceId &&
          other.reviewJson == this.reviewJson);
}

class EntriesCompanion extends UpdateCompanion<Entry> {
  final Value<String> id;
  final Value<String> vehicleId;
  final Value<String> kind;
  final Value<String> occurredOn;
  final Value<int?> occurredMin;
  final Value<int> daySeq;
  final Value<String?> segmentId;
  final Value<int?> odometerM;
  final Value<String?> placeId;
  final Value<String?> title;
  final Value<String?> note;
  final Value<int> noteIsPrivate;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> hlc;
  final Value<String> deviceId;
  final Value<String?> reviewJson;
  final Value<int> rowid;
  const EntriesCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.kind = const Value.absent(),
    this.occurredOn = const Value.absent(),
    this.occurredMin = const Value.absent(),
    this.daySeq = const Value.absent(),
    this.segmentId = const Value.absent(),
    this.odometerM = const Value.absent(),
    this.placeId = const Value.absent(),
    this.title = const Value.absent(),
    this.note = const Value.absent(),
    this.noteIsPrivate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.hlc = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.reviewJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntriesCompanion.insert({
    required String id,
    required String vehicleId,
    required String kind,
    required String occurredOn,
    this.occurredMin = const Value.absent(),
    this.daySeq = const Value.absent(),
    this.segmentId = const Value.absent(),
    this.odometerM = const Value.absent(),
    this.placeId = const Value.absent(),
    this.title = const Value.absent(),
    this.note = const Value.absent(),
    this.noteIsPrivate = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String hlc,
    required String deviceId,
    this.reviewJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       vehicleId = Value(vehicleId),
       kind = Value(kind),
       occurredOn = Value(occurredOn),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       hlc = Value(hlc),
       deviceId = Value(deviceId);
  static Insertable<Entry> custom({
    Expression<String>? id,
    Expression<String>? vehicleId,
    Expression<String>? kind,
    Expression<String>? occurredOn,
    Expression<int>? occurredMin,
    Expression<int>? daySeq,
    Expression<String>? segmentId,
    Expression<int>? odometerM,
    Expression<String>? placeId,
    Expression<String>? title,
    Expression<String>? note,
    Expression<int>? noteIsPrivate,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? hlc,
    Expression<String>? deviceId,
    Expression<String>? reviewJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (kind != null) 'kind': kind,
      if (occurredOn != null) 'occurred_on': occurredOn,
      if (occurredMin != null) 'occurred_min': occurredMin,
      if (daySeq != null) 'day_seq': daySeq,
      if (segmentId != null) 'segment_id': segmentId,
      if (odometerM != null) 'odometer_m': odometerM,
      if (placeId != null) 'place_id': placeId,
      if (title != null) 'title': title,
      if (note != null) 'note': note,
      if (noteIsPrivate != null) 'note_is_private': noteIsPrivate,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (hlc != null) 'hlc': hlc,
      if (deviceId != null) 'device_id': deviceId,
      if (reviewJson != null) 'review_json': reviewJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? vehicleId,
    Value<String>? kind,
    Value<String>? occurredOn,
    Value<int?>? occurredMin,
    Value<int>? daySeq,
    Value<String?>? segmentId,
    Value<int?>? odometerM,
    Value<String?>? placeId,
    Value<String?>? title,
    Value<String?>? note,
    Value<int>? noteIsPrivate,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? hlc,
    Value<String>? deviceId,
    Value<String?>? reviewJson,
    Value<int>? rowid,
  }) {
    return EntriesCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      kind: kind ?? this.kind,
      occurredOn: occurredOn ?? this.occurredOn,
      occurredMin: occurredMin ?? this.occurredMin,
      daySeq: daySeq ?? this.daySeq,
      segmentId: segmentId ?? this.segmentId,
      odometerM: odometerM ?? this.odometerM,
      placeId: placeId ?? this.placeId,
      title: title ?? this.title,
      note: note ?? this.note,
      noteIsPrivate: noteIsPrivate ?? this.noteIsPrivate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      hlc: hlc ?? this.hlc,
      deviceId: deviceId ?? this.deviceId,
      reviewJson: reviewJson ?? this.reviewJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (occurredOn.present) {
      map['occurred_on'] = Variable<String>(occurredOn.value);
    }
    if (occurredMin.present) {
      map['occurred_min'] = Variable<int>(occurredMin.value);
    }
    if (daySeq.present) {
      map['day_seq'] = Variable<int>(daySeq.value);
    }
    if (segmentId.present) {
      map['segment_id'] = Variable<String>(segmentId.value);
    }
    if (odometerM.present) {
      map['odometer_m'] = Variable<int>(odometerM.value);
    }
    if (placeId.present) {
      map['place_id'] = Variable<String>(placeId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (noteIsPrivate.present) {
      map['note_is_private'] = Variable<int>(noteIsPrivate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (reviewJson.present) {
      map['review_json'] = Variable<String>(reviewJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntriesCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('kind: $kind, ')
          ..write('occurredOn: $occurredOn, ')
          ..write('occurredMin: $occurredMin, ')
          ..write('daySeq: $daySeq, ')
          ..write('segmentId: $segmentId, ')
          ..write('odometerM: $odometerM, ')
          ..write('placeId: $placeId, ')
          ..write('title: $title, ')
          ..write('note: $note, ')
          ..write('noteIsPrivate: $noteIsPrivate, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId, ')
          ..write('reviewJson: $reviewJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class VTimelineData extends DataClass {
  final String id;
  final String vehicleId;
  final String kind;
  final String occurredOn;
  final int? occurredMin;
  final int daySeq;
  final String? segmentId;
  final int? odometerM;
  final String? placeId;
  final String? title;
  final String? note;
  final int noteIsPrivate;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String hlc;
  final String deviceId;
  final String? reviewJson;
  final int? segmentSeq;
  final int? totalM;
  const VTimelineData({
    required this.id,
    required this.vehicleId,
    required this.kind,
    required this.occurredOn,
    this.occurredMin,
    required this.daySeq,
    this.segmentId,
    this.odometerM,
    this.placeId,
    this.title,
    this.note,
    required this.noteIsPrivate,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.hlc,
    required this.deviceId,
    this.reviewJson,
    this.segmentSeq,
    this.totalM,
  });
  factory VTimelineData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VTimelineData(
      id: serializer.fromJson<String>(json['id']),
      vehicleId: serializer.fromJson<String>(json['vehicle_id']),
      kind: serializer.fromJson<String>(json['kind']),
      occurredOn: serializer.fromJson<String>(json['occurred_on']),
      occurredMin: serializer.fromJson<int?>(json['occurred_min']),
      daySeq: serializer.fromJson<int>(json['day_seq']),
      segmentId: serializer.fromJson<String?>(json['segment_id']),
      odometerM: serializer.fromJson<int?>(json['odometer_m']),
      placeId: serializer.fromJson<String?>(json['place_id']),
      title: serializer.fromJson<String?>(json['title']),
      note: serializer.fromJson<String?>(json['note']),
      noteIsPrivate: serializer.fromJson<int>(json['note_is_private']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      deletedAt: serializer.fromJson<int?>(json['deleted_at']),
      hlc: serializer.fromJson<String>(json['hlc']),
      deviceId: serializer.fromJson<String>(json['device_id']),
      reviewJson: serializer.fromJson<String?>(json['review_json']),
      segmentSeq: serializer.fromJson<int?>(json['segment_seq']),
      totalM: serializer.fromJson<int?>(json['total_m']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vehicle_id': serializer.toJson<String>(vehicleId),
      'kind': serializer.toJson<String>(kind),
      'occurred_on': serializer.toJson<String>(occurredOn),
      'occurred_min': serializer.toJson<int?>(occurredMin),
      'day_seq': serializer.toJson<int>(daySeq),
      'segment_id': serializer.toJson<String?>(segmentId),
      'odometer_m': serializer.toJson<int?>(odometerM),
      'place_id': serializer.toJson<String?>(placeId),
      'title': serializer.toJson<String?>(title),
      'note': serializer.toJson<String?>(note),
      'note_is_private': serializer.toJson<int>(noteIsPrivate),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'deleted_at': serializer.toJson<int?>(deletedAt),
      'hlc': serializer.toJson<String>(hlc),
      'device_id': serializer.toJson<String>(deviceId),
      'review_json': serializer.toJson<String?>(reviewJson),
      'segment_seq': serializer.toJson<int?>(segmentSeq),
      'total_m': serializer.toJson<int?>(totalM),
    };
  }

  VTimelineData copyWith({
    String? id,
    String? vehicleId,
    String? kind,
    String? occurredOn,
    Value<int?> occurredMin = const Value.absent(),
    int? daySeq,
    Value<String?> segmentId = const Value.absent(),
    Value<int?> odometerM = const Value.absent(),
    Value<String?> placeId = const Value.absent(),
    Value<String?> title = const Value.absent(),
    Value<String?> note = const Value.absent(),
    int? noteIsPrivate,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? hlc,
    String? deviceId,
    Value<String?> reviewJson = const Value.absent(),
    Value<int?> segmentSeq = const Value.absent(),
    Value<int?> totalM = const Value.absent(),
  }) => VTimelineData(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    kind: kind ?? this.kind,
    occurredOn: occurredOn ?? this.occurredOn,
    occurredMin: occurredMin.present ? occurredMin.value : this.occurredMin,
    daySeq: daySeq ?? this.daySeq,
    segmentId: segmentId.present ? segmentId.value : this.segmentId,
    odometerM: odometerM.present ? odometerM.value : this.odometerM,
    placeId: placeId.present ? placeId.value : this.placeId,
    title: title.present ? title.value : this.title,
    note: note.present ? note.value : this.note,
    noteIsPrivate: noteIsPrivate ?? this.noteIsPrivate,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    hlc: hlc ?? this.hlc,
    deviceId: deviceId ?? this.deviceId,
    reviewJson: reviewJson.present ? reviewJson.value : this.reviewJson,
    segmentSeq: segmentSeq.present ? segmentSeq.value : this.segmentSeq,
    totalM: totalM.present ? totalM.value : this.totalM,
  );
  @override
  String toString() {
    return (StringBuffer('VTimelineData(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('kind: $kind, ')
          ..write('occurredOn: $occurredOn, ')
          ..write('occurredMin: $occurredMin, ')
          ..write('daySeq: $daySeq, ')
          ..write('segmentId: $segmentId, ')
          ..write('odometerM: $odometerM, ')
          ..write('placeId: $placeId, ')
          ..write('title: $title, ')
          ..write('note: $note, ')
          ..write('noteIsPrivate: $noteIsPrivate, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId, ')
          ..write('reviewJson: $reviewJson, ')
          ..write('segmentSeq: $segmentSeq, ')
          ..write('totalM: $totalM')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    kind,
    occurredOn,
    occurredMin,
    daySeq,
    segmentId,
    odometerM,
    placeId,
    title,
    note,
    noteIsPrivate,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
    reviewJson,
    segmentSeq,
    totalM,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VTimelineData &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.kind == this.kind &&
          other.occurredOn == this.occurredOn &&
          other.occurredMin == this.occurredMin &&
          other.daySeq == this.daySeq &&
          other.segmentId == this.segmentId &&
          other.odometerM == this.odometerM &&
          other.placeId == this.placeId &&
          other.title == this.title &&
          other.note == this.note &&
          other.noteIsPrivate == this.noteIsPrivate &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.hlc == this.hlc &&
          other.deviceId == this.deviceId &&
          other.reviewJson == this.reviewJson &&
          other.segmentSeq == this.segmentSeq &&
          other.totalM == this.totalM);
}

class VTimeline extends ViewInfo<VTimeline, VTimelineData>
    implements HasResultSet {
  final String? _alias;
  @override
  final _$BaseRodaje attachedDatabase;
  VTimeline(this.attachedDatabase, [this._alias]);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    kind,
    occurredOn,
    occurredMin,
    daySeq,
    segmentId,
    odometerM,
    placeId,
    title,
    note,
    noteIsPrivate,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
    reviewJson,
    segmentSeq,
    totalM,
  ];
  @override
  String get aliasedName => _alias ?? entityName;
  @override
  String get entityName => 'v_timeline';
  @override
  Map<SqlDialect, String> get createViewStatements => {
    SqlDialect.sqlite:
        'CREATE VIEW v_timeline AS SELECT e.*, b.seq AS segment_seq, b.base_total_m + (e.odometer_m - b.start_reading_m) AS total_m FROM entries AS e LEFT JOIN v_segment_base AS b ON b.segment_id = e.segment_id WHERE e.deleted_at IS NULL',
  };
  @override
  VTimeline get asDslTable => this;
  @override
  VTimelineData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VTimelineData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      occurredOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_on'],
      )!,
      occurredMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_min'],
      ),
      daySeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_seq'],
      )!,
      segmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}segment_id'],
      ),
      odometerM: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}odometer_m'],
      ),
      placeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      noteIsPrivate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}note_is_private'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      hlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hlc'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      reviewJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}review_json'],
      ),
      segmentSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}segment_seq'],
      ),
      totalM: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_m'],
      ),
    );
  }

  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> occurredOn = GeneratedColumn<String>(
    'occurred_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<int> occurredMin = GeneratedColumn<int>(
    'occurred_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
  );
  late final GeneratedColumn<int> daySeq = GeneratedColumn<int>(
    'day_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
  );
  late final GeneratedColumn<String> segmentId = GeneratedColumn<String>(
    'segment_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<int> odometerM = GeneratedColumn<int>(
    'odometer_m',
    aliasedName,
    true,
    type: DriftSqlType.int,
  );
  late final GeneratedColumn<String> placeId = GeneratedColumn<String>(
    'place_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<int> noteIsPrivate = GeneratedColumn<int>(
    'note_is_private',
    aliasedName,
    false,
    type: DriftSqlType.int,
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
  );
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
  );
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> reviewJson = GeneratedColumn<String>(
    'review_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<int> segmentSeq = GeneratedColumn<int>(
    'segment_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
  );
  late final GeneratedColumn<int> totalM = GeneratedColumn<int>(
    'total_m',
    aliasedName,
    true,
    type: DriftSqlType.int,
  );
  @override
  VTimeline createAlias(String alias) {
    return VTimeline(attachedDatabase, alias);
  }

  @override
  Query? get query => null;
  @override
  Set<String> get readTables => const {
    'entries',
    'odometer_segments',
    'vehicles',
    'places',
  };
}

class Attachments extends Table with TableInfo<Attachments, Attachment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Attachments(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY',
  );
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES entries(id)',
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(sha256) = 64)',
  );
  static const VerificationMeta _mimeMeta = const VerificationMeta('mime');
  late final GeneratedColumn<String> mime = GeneratedColumn<String>(
    'mime',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  late final GeneratedColumn<int> bytes = GeneratedColumn<int>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (bytes > 0)',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (kind IN (\'photo\', \'receipt\', \'document\'))',
  );
  static const VerificationMeta _isSensitiveMeta = const VerificationMeta(
    'isSensitive',
  );
  late final GeneratedColumn<int> isSensitive = GeneratedColumn<int>(
    'is_sensitive',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1 CHECK (is_sensitive IN (0, 1))',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entryId,
    sha256,
    mime,
    bytes,
    kind,
    isSensitive,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attachments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Attachment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('mime')) {
      context.handle(
        _mimeMeta,
        mime.isAcceptableOrUnknown(data['mime']!, _mimeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('is_sensitive')) {
      context.handle(
        _isSensitiveMeta,
        isSensitive.isAcceptableOrUnknown(
          data['is_sensitive']!,
          _isSensitiveMeta,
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
    if (data.containsKey('hlc')) {
      context.handle(
        _hlcMeta,
        hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta),
      );
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Attachment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Attachment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      mime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bytes'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      isSensitive: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_sensitive'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      hlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hlc'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
    );
  }

  @override
  Attachments createAlias(String alias) {
    return Attachments(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class Attachment extends DataClass implements Insertable<Attachment> {
  final String id;
  final String entryId;
  final String sha256;

  /// el archivo se guarda con este nombre
  final String mime;
  final int bytes;
  final String kind;
  final int isSensitive;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String hlc;
  final String deviceId;
  const Attachment({
    required this.id,
    required this.entryId,
    required this.sha256,
    required this.mime,
    required this.bytes,
    required this.kind,
    required this.isSensitive,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.hlc,
    required this.deviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entry_id'] = Variable<String>(entryId);
    map['sha256'] = Variable<String>(sha256);
    map['mime'] = Variable<String>(mime);
    map['bytes'] = Variable<int>(bytes);
    map['kind'] = Variable<String>(kind);
    map['is_sensitive'] = Variable<int>(isSensitive);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['hlc'] = Variable<String>(hlc);
    map['device_id'] = Variable<String>(deviceId);
    return map;
  }

  AttachmentsCompanion toCompanion(bool nullToAbsent) {
    return AttachmentsCompanion(
      id: Value(id),
      entryId: Value(entryId),
      sha256: Value(sha256),
      mime: Value(mime),
      bytes: Value(bytes),
      kind: Value(kind),
      isSensitive: Value(isSensitive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      hlc: Value(hlc),
      deviceId: Value(deviceId),
    );
  }

  factory Attachment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Attachment(
      id: serializer.fromJson<String>(json['id']),
      entryId: serializer.fromJson<String>(json['entry_id']),
      sha256: serializer.fromJson<String>(json['sha256']),
      mime: serializer.fromJson<String>(json['mime']),
      bytes: serializer.fromJson<int>(json['bytes']),
      kind: serializer.fromJson<String>(json['kind']),
      isSensitive: serializer.fromJson<int>(json['is_sensitive']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      deletedAt: serializer.fromJson<int?>(json['deleted_at']),
      hlc: serializer.fromJson<String>(json['hlc']),
      deviceId: serializer.fromJson<String>(json['device_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entry_id': serializer.toJson<String>(entryId),
      'sha256': serializer.toJson<String>(sha256),
      'mime': serializer.toJson<String>(mime),
      'bytes': serializer.toJson<int>(bytes),
      'kind': serializer.toJson<String>(kind),
      'is_sensitive': serializer.toJson<int>(isSensitive),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'deleted_at': serializer.toJson<int?>(deletedAt),
      'hlc': serializer.toJson<String>(hlc),
      'device_id': serializer.toJson<String>(deviceId),
    };
  }

  Attachment copyWith({
    String? id,
    String? entryId,
    String? sha256,
    String? mime,
    int? bytes,
    String? kind,
    int? isSensitive,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? hlc,
    String? deviceId,
  }) => Attachment(
    id: id ?? this.id,
    entryId: entryId ?? this.entryId,
    sha256: sha256 ?? this.sha256,
    mime: mime ?? this.mime,
    bytes: bytes ?? this.bytes,
    kind: kind ?? this.kind,
    isSensitive: isSensitive ?? this.isSensitive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    hlc: hlc ?? this.hlc,
    deviceId: deviceId ?? this.deviceId,
  );
  Attachment copyWithCompanion(AttachmentsCompanion data) {
    return Attachment(
      id: data.id.present ? data.id.value : this.id,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      mime: data.mime.present ? data.mime.value : this.mime,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      kind: data.kind.present ? data.kind.value : this.kind,
      isSensitive: data.isSensitive.present
          ? data.isSensitive.value
          : this.isSensitive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Attachment(')
          ..write('id: $id, ')
          ..write('entryId: $entryId, ')
          ..write('sha256: $sha256, ')
          ..write('mime: $mime, ')
          ..write('bytes: $bytes, ')
          ..write('kind: $kind, ')
          ..write('isSensitive: $isSensitive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entryId,
    sha256,
    mime,
    bytes,
    kind,
    isSensitive,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Attachment &&
          other.id == this.id &&
          other.entryId == this.entryId &&
          other.sha256 == this.sha256 &&
          other.mime == this.mime &&
          other.bytes == this.bytes &&
          other.kind == this.kind &&
          other.isSensitive == this.isSensitive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.hlc == this.hlc &&
          other.deviceId == this.deviceId);
}

class AttachmentsCompanion extends UpdateCompanion<Attachment> {
  final Value<String> id;
  final Value<String> entryId;
  final Value<String> sha256;
  final Value<String> mime;
  final Value<int> bytes;
  final Value<String> kind;
  final Value<int> isSensitive;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> hlc;
  final Value<String> deviceId;
  final Value<int> rowid;
  const AttachmentsCompanion({
    this.id = const Value.absent(),
    this.entryId = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.mime = const Value.absent(),
    this.bytes = const Value.absent(),
    this.kind = const Value.absent(),
    this.isSensitive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.hlc = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttachmentsCompanion.insert({
    required String id,
    required String entryId,
    required String sha256,
    required String mime,
    required int bytes,
    required String kind,
    this.isSensitive = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String hlc,
    required String deviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       entryId = Value(entryId),
       sha256 = Value(sha256),
       mime = Value(mime),
       bytes = Value(bytes),
       kind = Value(kind),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       hlc = Value(hlc),
       deviceId = Value(deviceId);
  static Insertable<Attachment> custom({
    Expression<String>? id,
    Expression<String>? entryId,
    Expression<String>? sha256,
    Expression<String>? mime,
    Expression<int>? bytes,
    Expression<String>? kind,
    Expression<int>? isSensitive,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? hlc,
    Expression<String>? deviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entryId != null) 'entry_id': entryId,
      if (sha256 != null) 'sha256': sha256,
      if (mime != null) 'mime': mime,
      if (bytes != null) 'bytes': bytes,
      if (kind != null) 'kind': kind,
      if (isSensitive != null) 'is_sensitive': isSensitive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (hlc != null) 'hlc': hlc,
      if (deviceId != null) 'device_id': deviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttachmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? entryId,
    Value<String>? sha256,
    Value<String>? mime,
    Value<int>? bytes,
    Value<String>? kind,
    Value<int>? isSensitive,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? hlc,
    Value<String>? deviceId,
    Value<int>? rowid,
  }) {
    return AttachmentsCompanion(
      id: id ?? this.id,
      entryId: entryId ?? this.entryId,
      sha256: sha256 ?? this.sha256,
      mime: mime ?? this.mime,
      bytes: bytes ?? this.bytes,
      kind: kind ?? this.kind,
      isSensitive: isSensitive ?? this.isSensitive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      hlc: hlc ?? this.hlc,
      deviceId: deviceId ?? this.deviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (mime.present) {
      map['mime'] = Variable<String>(mime.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<int>(bytes.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (isSensitive.present) {
      map['is_sensitive'] = Variable<int>(isSensitive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentsCompanion(')
          ..write('id: $id, ')
          ..write('entryId: $entryId, ')
          ..write('sha256: $sha256, ')
          ..write('mime: $mime, ')
          ..write('bytes: $bytes, ')
          ..write('kind: $kind, ')
          ..write('isSensitive: $isSensitive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ChangeLog extends Table with TableInfo<ChangeLog, ChangeLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ChangeLog(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'PRIMARY KEY AUTOINCREMENT',
  );
  static const VerificationMeta _tableName$Meta = const VerificationMeta(
    'tableName\$',
  );
  late final GeneratedColumn<String> tableName$ = GeneratedColumn<String>(
    'table_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _rowIdMeta = const VerificationMeta('rowId');
  late final GeneratedColumn<String> rowId = GeneratedColumn<String>(
    'row_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _opMeta = const VerificationMeta('op');
  late final GeneratedColumn<String> op = GeneratedColumn<String>(
    'op',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (op IN (\'insert\', \'update\', \'delete\', \'restore\', \'merge\'))',
  );
  static const VerificationMeta _beforeJsonMeta = const VerificationMeta(
    'beforeJson',
  );
  late final GeneratedColumn<String> beforeJson = GeneratedColumn<String>(
    'before_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _afterJsonMeta = const VerificationMeta(
    'afterJson',
  );
  late final GeneratedColumn<String> afterJson = GeneratedColumn<String>(
    'after_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  late final GeneratedColumn<int> syncedAt = GeneratedColumn<int>(
    'synced_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    tableName$,
    rowId,
    op,
    beforeJson,
    afterJson,
    reason,
    hlc,
    deviceId,
    syncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'change_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChangeLogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('table_name')) {
      context.handle(
        _tableName$Meta,
        tableName$.isAcceptableOrUnknown(data['table_name']!, _tableName$Meta),
      );
    } else if (isInserting) {
      context.missing(_tableName$Meta);
    }
    if (data.containsKey('row_id')) {
      context.handle(
        _rowIdMeta,
        rowId.isAcceptableOrUnknown(data['row_id']!, _rowIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rowIdMeta);
    }
    if (data.containsKey('op')) {
      context.handle(_opMeta, op.isAcceptableOrUnknown(data['op']!, _opMeta));
    } else if (isInserting) {
      context.missing(_opMeta);
    }
    if (data.containsKey('before_json')) {
      context.handle(
        _beforeJsonMeta,
        beforeJson.isAcceptableOrUnknown(data['before_json']!, _beforeJsonMeta),
      );
    }
    if (data.containsKey('after_json')) {
      context.handle(
        _afterJsonMeta,
        afterJson.isAcceptableOrUnknown(data['after_json']!, _afterJsonMeta),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('hlc')) {
      context.handle(
        _hlcMeta,
        hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta),
      );
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  ChangeLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChangeLogData(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      tableName$: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}table_name'],
      )!,
      rowId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}row_id'],
      )!,
      op: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op'],
      )!,
      beforeJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}before_json'],
      ),
      afterJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}after_json'],
      ),
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      hlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hlc'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}synced_at'],
      ),
    );
  }

  @override
  ChangeLog createAlias(String alias) {
    return ChangeLog(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class ChangeLogData extends DataClass implements Insertable<ChangeLogData> {
  final int seq;
  final String tableName$;
  final String rowId;
  final String op;
  final String? beforeJson;
  final String? afterJson;
  final String? reason;

  /// obligatorio en correcciones retroactivas
  final String hlc;
  final String deviceId;
  final int? syncedAt;
  const ChangeLogData({
    required this.seq,
    required this.tableName$,
    required this.rowId,
    required this.op,
    this.beforeJson,
    this.afterJson,
    this.reason,
    required this.hlc,
    required this.deviceId,
    this.syncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['table_name'] = Variable<String>(tableName$);
    map['row_id'] = Variable<String>(rowId);
    map['op'] = Variable<String>(op);
    if (!nullToAbsent || beforeJson != null) {
      map['before_json'] = Variable<String>(beforeJson);
    }
    if (!nullToAbsent || afterJson != null) {
      map['after_json'] = Variable<String>(afterJson);
    }
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    map['hlc'] = Variable<String>(hlc);
    map['device_id'] = Variable<String>(deviceId);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<int>(syncedAt);
    }
    return map;
  }

  ChangeLogCompanion toCompanion(bool nullToAbsent) {
    return ChangeLogCompanion(
      seq: Value(seq),
      tableName$: Value(tableName$),
      rowId: Value(rowId),
      op: Value(op),
      beforeJson: beforeJson == null && nullToAbsent
          ? const Value.absent()
          : Value(beforeJson),
      afterJson: afterJson == null && nullToAbsent
          ? const Value.absent()
          : Value(afterJson),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      hlc: Value(hlc),
      deviceId: Value(deviceId),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
    );
  }

  factory ChangeLogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChangeLogData(
      seq: serializer.fromJson<int>(json['seq']),
      tableName$: serializer.fromJson<String>(json['table_name']),
      rowId: serializer.fromJson<String>(json['row_id']),
      op: serializer.fromJson<String>(json['op']),
      beforeJson: serializer.fromJson<String?>(json['before_json']),
      afterJson: serializer.fromJson<String?>(json['after_json']),
      reason: serializer.fromJson<String?>(json['reason']),
      hlc: serializer.fromJson<String>(json['hlc']),
      deviceId: serializer.fromJson<String>(json['device_id']),
      syncedAt: serializer.fromJson<int?>(json['synced_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'table_name': serializer.toJson<String>(tableName$),
      'row_id': serializer.toJson<String>(rowId),
      'op': serializer.toJson<String>(op),
      'before_json': serializer.toJson<String?>(beforeJson),
      'after_json': serializer.toJson<String?>(afterJson),
      'reason': serializer.toJson<String?>(reason),
      'hlc': serializer.toJson<String>(hlc),
      'device_id': serializer.toJson<String>(deviceId),
      'synced_at': serializer.toJson<int?>(syncedAt),
    };
  }

  ChangeLogData copyWith({
    int? seq,
    String? tableName$,
    String? rowId,
    String? op,
    Value<String?> beforeJson = const Value.absent(),
    Value<String?> afterJson = const Value.absent(),
    Value<String?> reason = const Value.absent(),
    String? hlc,
    String? deviceId,
    Value<int?> syncedAt = const Value.absent(),
  }) => ChangeLogData(
    seq: seq ?? this.seq,
    tableName$: tableName$ ?? this.tableName$,
    rowId: rowId ?? this.rowId,
    op: op ?? this.op,
    beforeJson: beforeJson.present ? beforeJson.value : this.beforeJson,
    afterJson: afterJson.present ? afterJson.value : this.afterJson,
    reason: reason.present ? reason.value : this.reason,
    hlc: hlc ?? this.hlc,
    deviceId: deviceId ?? this.deviceId,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
  );
  ChangeLogData copyWithCompanion(ChangeLogCompanion data) {
    return ChangeLogData(
      seq: data.seq.present ? data.seq.value : this.seq,
      tableName$: data.tableName$.present
          ? data.tableName$.value
          : this.tableName$,
      rowId: data.rowId.present ? data.rowId.value : this.rowId,
      op: data.op.present ? data.op.value : this.op,
      beforeJson: data.beforeJson.present
          ? data.beforeJson.value
          : this.beforeJson,
      afterJson: data.afterJson.present ? data.afterJson.value : this.afterJson,
      reason: data.reason.present ? data.reason.value : this.reason,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChangeLogData(')
          ..write('seq: $seq, ')
          ..write('tableName\$: ${tableName$}, ')
          ..write('rowId: $rowId, ')
          ..write('op: $op, ')
          ..write('beforeJson: $beforeJson, ')
          ..write('afterJson: $afterJson, ')
          ..write('reason: $reason, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    seq,
    tableName$,
    rowId,
    op,
    beforeJson,
    afterJson,
    reason,
    hlc,
    deviceId,
    syncedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChangeLogData &&
          other.seq == this.seq &&
          other.tableName$ == this.tableName$ &&
          other.rowId == this.rowId &&
          other.op == this.op &&
          other.beforeJson == this.beforeJson &&
          other.afterJson == this.afterJson &&
          other.reason == this.reason &&
          other.hlc == this.hlc &&
          other.deviceId == this.deviceId &&
          other.syncedAt == this.syncedAt);
}

class ChangeLogCompanion extends UpdateCompanion<ChangeLogData> {
  final Value<int> seq;
  final Value<String> tableName$;
  final Value<String> rowId;
  final Value<String> op;
  final Value<String?> beforeJson;
  final Value<String?> afterJson;
  final Value<String?> reason;
  final Value<String> hlc;
  final Value<String> deviceId;
  final Value<int?> syncedAt;
  const ChangeLogCompanion({
    this.seq = const Value.absent(),
    this.tableName$ = const Value.absent(),
    this.rowId = const Value.absent(),
    this.op = const Value.absent(),
    this.beforeJson = const Value.absent(),
    this.afterJson = const Value.absent(),
    this.reason = const Value.absent(),
    this.hlc = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.syncedAt = const Value.absent(),
  });
  ChangeLogCompanion.insert({
    this.seq = const Value.absent(),
    required String tableName$,
    required String rowId,
    required String op,
    this.beforeJson = const Value.absent(),
    this.afterJson = const Value.absent(),
    this.reason = const Value.absent(),
    required String hlc,
    required String deviceId,
    this.syncedAt = const Value.absent(),
  }) : tableName$ = Value(tableName$),
       rowId = Value(rowId),
       op = Value(op),
       hlc = Value(hlc),
       deviceId = Value(deviceId);
  static Insertable<ChangeLogData> custom({
    Expression<int>? seq,
    Expression<String>? tableName$,
    Expression<String>? rowId,
    Expression<String>? op,
    Expression<String>? beforeJson,
    Expression<String>? afterJson,
    Expression<String>? reason,
    Expression<String>? hlc,
    Expression<String>? deviceId,
    Expression<int>? syncedAt,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (tableName$ != null) 'table_name': tableName$,
      if (rowId != null) 'row_id': rowId,
      if (op != null) 'op': op,
      if (beforeJson != null) 'before_json': beforeJson,
      if (afterJson != null) 'after_json': afterJson,
      if (reason != null) 'reason': reason,
      if (hlc != null) 'hlc': hlc,
      if (deviceId != null) 'device_id': deviceId,
      if (syncedAt != null) 'synced_at': syncedAt,
    });
  }

  ChangeLogCompanion copyWith({
    Value<int>? seq,
    Value<String>? tableName$,
    Value<String>? rowId,
    Value<String>? op,
    Value<String?>? beforeJson,
    Value<String?>? afterJson,
    Value<String?>? reason,
    Value<String>? hlc,
    Value<String>? deviceId,
    Value<int?>? syncedAt,
  }) {
    return ChangeLogCompanion(
      seq: seq ?? this.seq,
      tableName$: tableName$ ?? this.tableName$,
      rowId: rowId ?? this.rowId,
      op: op ?? this.op,
      beforeJson: beforeJson ?? this.beforeJson,
      afterJson: afterJson ?? this.afterJson,
      reason: reason ?? this.reason,
      hlc: hlc ?? this.hlc,
      deviceId: deviceId ?? this.deviceId,
      syncedAt: syncedAt ?? this.syncedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (tableName$.present) {
      map['table_name'] = Variable<String>(tableName$.value);
    }
    if (rowId.present) {
      map['row_id'] = Variable<String>(rowId.value);
    }
    if (op.present) {
      map['op'] = Variable<String>(op.value);
    }
    if (beforeJson.present) {
      map['before_json'] = Variable<String>(beforeJson.value);
    }
    if (afterJson.present) {
      map['after_json'] = Variable<String>(afterJson.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<int>(syncedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChangeLogCompanion(')
          ..write('seq: $seq, ')
          ..write('tableName\$: ${tableName$}, ')
          ..write('rowId: $rowId, ')
          ..write('op: $op, ')
          ..write('beforeJson: $beforeJson, ')
          ..write('afterJson: $afterJson, ')
          ..write('reason: $reason, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }
}

class SyncConflicts extends Table with TableInfo<SyncConflicts, SyncConflict> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  SyncConflicts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY',
  );
  static const VerificationMeta _tableName$Meta = const VerificationMeta(
    'tableName\$',
  );
  late final GeneratedColumn<String> tableName$ = GeneratedColumn<String>(
    'table_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _rowIdMeta = const VerificationMeta('rowId');
  late final GeneratedColumn<String> rowId = GeneratedColumn<String>(
    'row_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _localJsonMeta = const VerificationMeta(
    'localJson',
  );
  late final GeneratedColumn<String> localJson = GeneratedColumn<String>(
    'local_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _remoteJsonMeta = const VerificationMeta(
    'remoteJson',
  );
  late final GeneratedColumn<String> remoteJson = GeneratedColumn<String>(
    'remote_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT \'open\' CHECK (status IN (\'open\', \'kept_local\', \'kept_remote\', \'merged\'))',
    defaultValue: const CustomExpression('\'open\''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tableName$,
    rowId,
    localJson,
    remoteJson,
    status,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_conflicts';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncConflict> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('table_name')) {
      context.handle(
        _tableName$Meta,
        tableName$.isAcceptableOrUnknown(data['table_name']!, _tableName$Meta),
      );
    } else if (isInserting) {
      context.missing(_tableName$Meta);
    }
    if (data.containsKey('row_id')) {
      context.handle(
        _rowIdMeta,
        rowId.isAcceptableOrUnknown(data['row_id']!, _rowIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rowIdMeta);
    }
    if (data.containsKey('local_json')) {
      context.handle(
        _localJsonMeta,
        localJson.isAcceptableOrUnknown(data['local_json']!, _localJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_localJsonMeta);
    }
    if (data.containsKey('remote_json')) {
      context.handle(
        _remoteJsonMeta,
        remoteJson.isAcceptableOrUnknown(data['remote_json']!, _remoteJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_remoteJsonMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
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
  SyncConflict map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncConflict(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tableName$: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}table_name'],
      )!,
      rowId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}row_id'],
      )!,
      localJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_json'],
      )!,
      remoteJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_json'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  SyncConflicts createAlias(String alias) {
    return SyncConflicts(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class SyncConflict extends DataClass implements Insertable<SyncConflict> {
  final String id;
  final String tableName$;
  final String rowId;
  final String localJson;
  final String remoteJson;
  final String status;
  final int createdAt;
  const SyncConflict({
    required this.id,
    required this.tableName$,
    required this.rowId,
    required this.localJson,
    required this.remoteJson,
    required this.status,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['table_name'] = Variable<String>(tableName$);
    map['row_id'] = Variable<String>(rowId);
    map['local_json'] = Variable<String>(localJson);
    map['remote_json'] = Variable<String>(remoteJson);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  SyncConflictsCompanion toCompanion(bool nullToAbsent) {
    return SyncConflictsCompanion(
      id: Value(id),
      tableName$: Value(tableName$),
      rowId: Value(rowId),
      localJson: Value(localJson),
      remoteJson: Value(remoteJson),
      status: Value(status),
      createdAt: Value(createdAt),
    );
  }

  factory SyncConflict.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncConflict(
      id: serializer.fromJson<String>(json['id']),
      tableName$: serializer.fromJson<String>(json['table_name']),
      rowId: serializer.fromJson<String>(json['row_id']),
      localJson: serializer.fromJson<String>(json['local_json']),
      remoteJson: serializer.fromJson<String>(json['remote_json']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<int>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'table_name': serializer.toJson<String>(tableName$),
      'row_id': serializer.toJson<String>(rowId),
      'local_json': serializer.toJson<String>(localJson),
      'remote_json': serializer.toJson<String>(remoteJson),
      'status': serializer.toJson<String>(status),
      'created_at': serializer.toJson<int>(createdAt),
    };
  }

  SyncConflict copyWith({
    String? id,
    String? tableName$,
    String? rowId,
    String? localJson,
    String? remoteJson,
    String? status,
    int? createdAt,
  }) => SyncConflict(
    id: id ?? this.id,
    tableName$: tableName$ ?? this.tableName$,
    rowId: rowId ?? this.rowId,
    localJson: localJson ?? this.localJson,
    remoteJson: remoteJson ?? this.remoteJson,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
  );
  SyncConflict copyWithCompanion(SyncConflictsCompanion data) {
    return SyncConflict(
      id: data.id.present ? data.id.value : this.id,
      tableName$: data.tableName$.present
          ? data.tableName$.value
          : this.tableName$,
      rowId: data.rowId.present ? data.rowId.value : this.rowId,
      localJson: data.localJson.present ? data.localJson.value : this.localJson,
      remoteJson: data.remoteJson.present
          ? data.remoteJson.value
          : this.remoteJson,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncConflict(')
          ..write('id: $id, ')
          ..write('tableName\$: ${tableName$}, ')
          ..write('rowId: $rowId, ')
          ..write('localJson: $localJson, ')
          ..write('remoteJson: $remoteJson, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tableName$,
    rowId,
    localJson,
    remoteJson,
    status,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncConflict &&
          other.id == this.id &&
          other.tableName$ == this.tableName$ &&
          other.rowId == this.rowId &&
          other.localJson == this.localJson &&
          other.remoteJson == this.remoteJson &&
          other.status == this.status &&
          other.createdAt == this.createdAt);
}

class SyncConflictsCompanion extends UpdateCompanion<SyncConflict> {
  final Value<String> id;
  final Value<String> tableName$;
  final Value<String> rowId;
  final Value<String> localJson;
  final Value<String> remoteJson;
  final Value<String> status;
  final Value<int> createdAt;
  final Value<int> rowid;
  const SyncConflictsCompanion({
    this.id = const Value.absent(),
    this.tableName$ = const Value.absent(),
    this.rowId = const Value.absent(),
    this.localJson = const Value.absent(),
    this.remoteJson = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncConflictsCompanion.insert({
    required String id,
    required String tableName$,
    required String rowId,
    required String localJson,
    required String remoteJson,
    this.status = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tableName$ = Value(tableName$),
       rowId = Value(rowId),
       localJson = Value(localJson),
       remoteJson = Value(remoteJson),
       createdAt = Value(createdAt);
  static Insertable<SyncConflict> custom({
    Expression<String>? id,
    Expression<String>? tableName$,
    Expression<String>? rowId,
    Expression<String>? localJson,
    Expression<String>? remoteJson,
    Expression<String>? status,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tableName$ != null) 'table_name': tableName$,
      if (rowId != null) 'row_id': rowId,
      if (localJson != null) 'local_json': localJson,
      if (remoteJson != null) 'remote_json': remoteJson,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncConflictsCompanion copyWith({
    Value<String>? id,
    Value<String>? tableName$,
    Value<String>? rowId,
    Value<String>? localJson,
    Value<String>? remoteJson,
    Value<String>? status,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return SyncConflictsCompanion(
      id: id ?? this.id,
      tableName$: tableName$ ?? this.tableName$,
      rowId: rowId ?? this.rowId,
      localJson: localJson ?? this.localJson,
      remoteJson: remoteJson ?? this.remoteJson,
      status: status ?? this.status,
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
    if (tableName$.present) {
      map['table_name'] = Variable<String>(tableName$.value);
    }
    if (rowId.present) {
      map['row_id'] = Variable<String>(rowId.value);
    }
    if (localJson.present) {
      map['local_json'] = Variable<String>(localJson.value);
    }
    if (remoteJson.present) {
      map['remote_json'] = Variable<String>(remoteJson.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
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
    return (StringBuffer('SyncConflictsCompanion(')
          ..write('id: $id, ')
          ..write('tableName\$: ${tableName$}, ')
          ..write('rowId: $rowId, ')
          ..write('localJson: $localJson, ')
          ..write('remoteJson: $remoteJson, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class AppSettings extends Table with TableInfo<AppSettings, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AppSettings(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY',
  );
  static const VerificationMeta _valueJsonMeta = const VerificationMeta(
    'valueJson',
  );
  late final GeneratedColumn<String> valueJson = GeneratedColumn<String>(
    'value_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (json_valid(value_json))',
  );
  @override
  List<GeneratedColumn> get $columns => [key, valueJson];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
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
    if (data.containsKey('value_json')) {
      context.handle(
        _valueJsonMeta,
        valueJson.isAcceptableOrUnknown(data['value_json']!, _valueJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_valueJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      valueJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value_json'],
      )!,
    );
  }

  @override
  AppSettings createAlias(String alias) {
    return AppSettings(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String key;
  final String valueJson;
  const AppSetting({required this.key, required this.valueJson});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value_json'] = Variable<String>(valueJson);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), valueJson: Value(valueJson));
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      key: serializer.fromJson<String>(json['key']),
      valueJson: serializer.fromJson<String>(json['value_json']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value_json': serializer.toJson<String>(valueJson),
    };
  }

  AppSetting copyWith({String? key, String? valueJson}) =>
      AppSetting(key: key ?? this.key, valueJson: valueJson ?? this.valueJson);
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      key: data.key.present ? data.key.value : this.key,
      valueJson: data.valueJson.present ? data.valueJson.value : this.valueJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, valueJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.key == this.key &&
          other.valueJson == this.valueJson);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> key;
  final Value<String> valueJson;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.valueJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String valueJson,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       valueJson = Value(valueJson);
  static Insertable<AppSetting> custom({
    Expression<String>? key,
    Expression<String>? valueJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (valueJson != null) 'value_json': valueJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? valueJson,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      valueJson: valueJson ?? this.valueJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (valueJson.present) {
      map['value_json'] = Variable<String>(valueJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ReferenceValues extends Table
    with TableInfo<ReferenceValues, ReferenceValue> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ReferenceValues(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY',
  );
  static const VerificationMeta _makeMeta = const VerificationMeta('make');
  late final GeneratedColumn<String> make = GeneratedColumn<String>(
    'make',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _yearFromMeta = const VerificationMeta(
    'yearFrom',
  );
  late final GeneratedColumn<int> yearFrom = GeneratedColumn<int>(
    'year_from',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _yearToMeta = const VerificationMeta('yearTo');
  late final GeneratedColumn<int> yearTo = GeneratedColumn<int>(
    'year_to',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _metricMeta = const VerificationMeta('metric');
  late final GeneratedColumn<String> metric = GeneratedColumn<String>(
    'metric',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _lowMeta = const VerificationMeta('low');
  late final GeneratedColumn<double> low = GeneratedColumn<double>(
    'low',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _highMeta = const VerificationMeta('high');
  late final GeneratedColumn<double> high = GeneratedColumn<double>(
    'high',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sourceRefMeta = const VerificationMeta(
    'sourceRef',
  );
  late final GeneratedColumn<String> sourceRef = GeneratedColumn<String>(
    'source_ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(source_ref)) > 0)',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    make,
    model,
    yearFrom,
    yearTo,
    metric,
    low,
    high,
    sourceRef,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reference_values';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReferenceValue> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('make')) {
      context.handle(
        _makeMeta,
        make.isAcceptableOrUnknown(data['make']!, _makeMeta),
      );
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    }
    if (data.containsKey('year_from')) {
      context.handle(
        _yearFromMeta,
        yearFrom.isAcceptableOrUnknown(data['year_from']!, _yearFromMeta),
      );
    }
    if (data.containsKey('year_to')) {
      context.handle(
        _yearToMeta,
        yearTo.isAcceptableOrUnknown(data['year_to']!, _yearToMeta),
      );
    }
    if (data.containsKey('metric')) {
      context.handle(
        _metricMeta,
        metric.isAcceptableOrUnknown(data['metric']!, _metricMeta),
      );
    } else if (isInserting) {
      context.missing(_metricMeta);
    }
    if (data.containsKey('low')) {
      context.handle(
        _lowMeta,
        low.isAcceptableOrUnknown(data['low']!, _lowMeta),
      );
    } else if (isInserting) {
      context.missing(_lowMeta);
    }
    if (data.containsKey('high')) {
      context.handle(
        _highMeta,
        high.isAcceptableOrUnknown(data['high']!, _highMeta),
      );
    } else if (isInserting) {
      context.missing(_highMeta);
    }
    if (data.containsKey('source_ref')) {
      context.handle(
        _sourceRefMeta,
        sourceRef.isAcceptableOrUnknown(data['source_ref']!, _sourceRefMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceRefMeta);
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
    if (data.containsKey('hlc')) {
      context.handle(
        _hlcMeta,
        hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta),
      );
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReferenceValue map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReferenceValue(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      make: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}make'],
      ),
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      ),
      yearFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year_from'],
      ),
      yearTo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year_to'],
      ),
      metric: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metric'],
      )!,
      low: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}low'],
      )!,
      high: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}high'],
      )!,
      sourceRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_ref'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      hlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hlc'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
    );
  }

  @override
  ReferenceValues createAlias(String alias) {
    return ReferenceValues(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const ['CHECK (high >= low)'];
  @override
  bool get dontWriteConstraints => true;
}

class ReferenceValue extends DataClass implements Insertable<ReferenceValue> {
  final String id;
  final String? make;
  final String? model;
  final int? yearFrom;
  final int? yearTo;
  final String metric;

  /// 'fuel.l_per_100km'
  final double low;
  final double high;
  final String sourceRef;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String hlc;
  final String deviceId;
  const ReferenceValue({
    required this.id,
    this.make,
    this.model,
    this.yearFrom,
    this.yearTo,
    required this.metric,
    required this.low,
    required this.high,
    required this.sourceRef,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.hlc,
    required this.deviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || make != null) {
      map['make'] = Variable<String>(make);
    }
    if (!nullToAbsent || model != null) {
      map['model'] = Variable<String>(model);
    }
    if (!nullToAbsent || yearFrom != null) {
      map['year_from'] = Variable<int>(yearFrom);
    }
    if (!nullToAbsent || yearTo != null) {
      map['year_to'] = Variable<int>(yearTo);
    }
    map['metric'] = Variable<String>(metric);
    map['low'] = Variable<double>(low);
    map['high'] = Variable<double>(high);
    map['source_ref'] = Variable<String>(sourceRef);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['hlc'] = Variable<String>(hlc);
    map['device_id'] = Variable<String>(deviceId);
    return map;
  }

  ReferenceValuesCompanion toCompanion(bool nullToAbsent) {
    return ReferenceValuesCompanion(
      id: Value(id),
      make: make == null && nullToAbsent ? const Value.absent() : Value(make),
      model: model == null && nullToAbsent
          ? const Value.absent()
          : Value(model),
      yearFrom: yearFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(yearFrom),
      yearTo: yearTo == null && nullToAbsent
          ? const Value.absent()
          : Value(yearTo),
      metric: Value(metric),
      low: Value(low),
      high: Value(high),
      sourceRef: Value(sourceRef),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      hlc: Value(hlc),
      deviceId: Value(deviceId),
    );
  }

  factory ReferenceValue.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReferenceValue(
      id: serializer.fromJson<String>(json['id']),
      make: serializer.fromJson<String?>(json['make']),
      model: serializer.fromJson<String?>(json['model']),
      yearFrom: serializer.fromJson<int?>(json['year_from']),
      yearTo: serializer.fromJson<int?>(json['year_to']),
      metric: serializer.fromJson<String>(json['metric']),
      low: serializer.fromJson<double>(json['low']),
      high: serializer.fromJson<double>(json['high']),
      sourceRef: serializer.fromJson<String>(json['source_ref']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      deletedAt: serializer.fromJson<int?>(json['deleted_at']),
      hlc: serializer.fromJson<String>(json['hlc']),
      deviceId: serializer.fromJson<String>(json['device_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'make': serializer.toJson<String?>(make),
      'model': serializer.toJson<String?>(model),
      'year_from': serializer.toJson<int?>(yearFrom),
      'year_to': serializer.toJson<int?>(yearTo),
      'metric': serializer.toJson<String>(metric),
      'low': serializer.toJson<double>(low),
      'high': serializer.toJson<double>(high),
      'source_ref': serializer.toJson<String>(sourceRef),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'deleted_at': serializer.toJson<int?>(deletedAt),
      'hlc': serializer.toJson<String>(hlc),
      'device_id': serializer.toJson<String>(deviceId),
    };
  }

  ReferenceValue copyWith({
    String? id,
    Value<String?> make = const Value.absent(),
    Value<String?> model = const Value.absent(),
    Value<int?> yearFrom = const Value.absent(),
    Value<int?> yearTo = const Value.absent(),
    String? metric,
    double? low,
    double? high,
    String? sourceRef,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? hlc,
    String? deviceId,
  }) => ReferenceValue(
    id: id ?? this.id,
    make: make.present ? make.value : this.make,
    model: model.present ? model.value : this.model,
    yearFrom: yearFrom.present ? yearFrom.value : this.yearFrom,
    yearTo: yearTo.present ? yearTo.value : this.yearTo,
    metric: metric ?? this.metric,
    low: low ?? this.low,
    high: high ?? this.high,
    sourceRef: sourceRef ?? this.sourceRef,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    hlc: hlc ?? this.hlc,
    deviceId: deviceId ?? this.deviceId,
  );
  ReferenceValue copyWithCompanion(ReferenceValuesCompanion data) {
    return ReferenceValue(
      id: data.id.present ? data.id.value : this.id,
      make: data.make.present ? data.make.value : this.make,
      model: data.model.present ? data.model.value : this.model,
      yearFrom: data.yearFrom.present ? data.yearFrom.value : this.yearFrom,
      yearTo: data.yearTo.present ? data.yearTo.value : this.yearTo,
      metric: data.metric.present ? data.metric.value : this.metric,
      low: data.low.present ? data.low.value : this.low,
      high: data.high.present ? data.high.value : this.high,
      sourceRef: data.sourceRef.present ? data.sourceRef.value : this.sourceRef,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReferenceValue(')
          ..write('id: $id, ')
          ..write('make: $make, ')
          ..write('model: $model, ')
          ..write('yearFrom: $yearFrom, ')
          ..write('yearTo: $yearTo, ')
          ..write('metric: $metric, ')
          ..write('low: $low, ')
          ..write('high: $high, ')
          ..write('sourceRef: $sourceRef, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    make,
    model,
    yearFrom,
    yearTo,
    metric,
    low,
    high,
    sourceRef,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReferenceValue &&
          other.id == this.id &&
          other.make == this.make &&
          other.model == this.model &&
          other.yearFrom == this.yearFrom &&
          other.yearTo == this.yearTo &&
          other.metric == this.metric &&
          other.low == this.low &&
          other.high == this.high &&
          other.sourceRef == this.sourceRef &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.hlc == this.hlc &&
          other.deviceId == this.deviceId);
}

class ReferenceValuesCompanion extends UpdateCompanion<ReferenceValue> {
  final Value<String> id;
  final Value<String?> make;
  final Value<String?> model;
  final Value<int?> yearFrom;
  final Value<int?> yearTo;
  final Value<String> metric;
  final Value<double> low;
  final Value<double> high;
  final Value<String> sourceRef;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> hlc;
  final Value<String> deviceId;
  final Value<int> rowid;
  const ReferenceValuesCompanion({
    this.id = const Value.absent(),
    this.make = const Value.absent(),
    this.model = const Value.absent(),
    this.yearFrom = const Value.absent(),
    this.yearTo = const Value.absent(),
    this.metric = const Value.absent(),
    this.low = const Value.absent(),
    this.high = const Value.absent(),
    this.sourceRef = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.hlc = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReferenceValuesCompanion.insert({
    required String id,
    this.make = const Value.absent(),
    this.model = const Value.absent(),
    this.yearFrom = const Value.absent(),
    this.yearTo = const Value.absent(),
    required String metric,
    required double low,
    required double high,
    required String sourceRef,
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String hlc,
    required String deviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       metric = Value(metric),
       low = Value(low),
       high = Value(high),
       sourceRef = Value(sourceRef),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       hlc = Value(hlc),
       deviceId = Value(deviceId);
  static Insertable<ReferenceValue> custom({
    Expression<String>? id,
    Expression<String>? make,
    Expression<String>? model,
    Expression<int>? yearFrom,
    Expression<int>? yearTo,
    Expression<String>? metric,
    Expression<double>? low,
    Expression<double>? high,
    Expression<String>? sourceRef,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? hlc,
    Expression<String>? deviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (make != null) 'make': make,
      if (model != null) 'model': model,
      if (yearFrom != null) 'year_from': yearFrom,
      if (yearTo != null) 'year_to': yearTo,
      if (metric != null) 'metric': metric,
      if (low != null) 'low': low,
      if (high != null) 'high': high,
      if (sourceRef != null) 'source_ref': sourceRef,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (hlc != null) 'hlc': hlc,
      if (deviceId != null) 'device_id': deviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReferenceValuesCompanion copyWith({
    Value<String>? id,
    Value<String?>? make,
    Value<String?>? model,
    Value<int?>? yearFrom,
    Value<int?>? yearTo,
    Value<String>? metric,
    Value<double>? low,
    Value<double>? high,
    Value<String>? sourceRef,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? hlc,
    Value<String>? deviceId,
    Value<int>? rowid,
  }) {
    return ReferenceValuesCompanion(
      id: id ?? this.id,
      make: make ?? this.make,
      model: model ?? this.model,
      yearFrom: yearFrom ?? this.yearFrom,
      yearTo: yearTo ?? this.yearTo,
      metric: metric ?? this.metric,
      low: low ?? this.low,
      high: high ?? this.high,
      sourceRef: sourceRef ?? this.sourceRef,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      hlc: hlc ?? this.hlc,
      deviceId: deviceId ?? this.deviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (make.present) {
      map['make'] = Variable<String>(make.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (yearFrom.present) {
      map['year_from'] = Variable<int>(yearFrom.value);
    }
    if (yearTo.present) {
      map['year_to'] = Variable<int>(yearTo.value);
    }
    if (metric.present) {
      map['metric'] = Variable<String>(metric.value);
    }
    if (low.present) {
      map['low'] = Variable<double>(low.value);
    }
    if (high.present) {
      map['high'] = Variable<double>(high.value);
    }
    if (sourceRef.present) {
      map['source_ref'] = Variable<String>(sourceRef.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReferenceValuesCompanion(')
          ..write('id: $id, ')
          ..write('make: $make, ')
          ..write('model: $model, ')
          ..write('yearFrom: $yearFrom, ')
          ..write('yearTo: $yearTo, ')
          ..write('metric: $metric, ')
          ..write('low: $low, ')
          ..write('high: $high, ')
          ..write('sourceRef: $sourceRef, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Anomalies extends Table with TableInfo<Anomalies, Anomaly> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Anomalies(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY',
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES vehicles(id)',
  );
  static const VerificationMeta _ruleCodeMeta = const VerificationMeta(
    'ruleCode',
  );
  late final GeneratedColumn<String> ruleCode = GeneratedColumn<String>(
    'rule_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _ruleVersionMeta = const VerificationMeta(
    'ruleVersion',
  );
  late final GeneratedColumn<int> ruleVersion = GeneratedColumn<int>(
    'rule_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _fingerprintMeta = const VerificationMeta(
    'fingerprint',
  );
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
    'fingerprint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (level IN (\'info\', \'warning\', \'priority\'))',
  );
  static const VerificationMeta _computedJsonMeta = const VerificationMeta(
    'computedJson',
  );
  late final GeneratedColumn<String> computedJson = GeneratedColumn<String>(
    'computed_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (json_valid(computed_json))',
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT \'new\' CHECK (status IN (\'new\', \'confirmed\', \'dismissed\', \'resolved\', \'obsolete\'))',
    defaultValue: const CustomExpression('\'new\''),
  );
  static const VerificationMeta _dismissReasonMeta = const VerificationMeta(
    'dismissReason',
  );
  late final GeneratedColumn<String> dismissReason = GeneratedColumn<String>(
    'dismiss_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    ruleCode,
    ruleVersion,
    fingerprint,
    level,
    computedJson,
    status,
    dismissReason,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'anomalies';
  @override
  VerificationContext validateIntegrity(
    Insertable<Anomaly> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('rule_code')) {
      context.handle(
        _ruleCodeMeta,
        ruleCode.isAcceptableOrUnknown(data['rule_code']!, _ruleCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_ruleCodeMeta);
    }
    if (data.containsKey('rule_version')) {
      context.handle(
        _ruleVersionMeta,
        ruleVersion.isAcceptableOrUnknown(
          data['rule_version']!,
          _ruleVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ruleVersionMeta);
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
        _fingerprintMeta,
        fingerprint.isAcceptableOrUnknown(
          data['fingerprint']!,
          _fingerprintMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fingerprintMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('computed_json')) {
      context.handle(
        _computedJsonMeta,
        computedJson.isAcceptableOrUnknown(
          data['computed_json']!,
          _computedJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_computedJsonMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('dismiss_reason')) {
      context.handle(
        _dismissReasonMeta,
        dismissReason.isAcceptableOrUnknown(
          data['dismiss_reason']!,
          _dismissReasonMeta,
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
    if (data.containsKey('hlc')) {
      context.handle(
        _hlcMeta,
        hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta),
      );
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Anomaly map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Anomaly(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      ruleCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_code'],
      )!,
      ruleVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rule_version'],
      )!,
      fingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      computedJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}computed_json'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      dismissReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dismiss_reason'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      hlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hlc'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
    );
  }

  @override
  Anomalies createAlias(String alias) {
    return Anomalies(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class Anomaly extends DataClass implements Insertable<Anomaly> {
  final String id;
  final String vehicleId;
  final String ruleCode;
  final int ruleVersion;
  final String fingerprint;

  /// regla + registros: evita repetir la misma alerta
  final String level;
  final String computedJson;

  /// valores, umbrales y n usados
  final String status;
  final String? dismissReason;

  /// 'traffic','terrain','weather','load','wrong_record'...
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String hlc;
  final String deviceId;
  const Anomaly({
    required this.id,
    required this.vehicleId,
    required this.ruleCode,
    required this.ruleVersion,
    required this.fingerprint,
    required this.level,
    required this.computedJson,
    required this.status,
    this.dismissReason,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.hlc,
    required this.deviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['rule_code'] = Variable<String>(ruleCode);
    map['rule_version'] = Variable<int>(ruleVersion);
    map['fingerprint'] = Variable<String>(fingerprint);
    map['level'] = Variable<String>(level);
    map['computed_json'] = Variable<String>(computedJson);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || dismissReason != null) {
      map['dismiss_reason'] = Variable<String>(dismissReason);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['hlc'] = Variable<String>(hlc);
    map['device_id'] = Variable<String>(deviceId);
    return map;
  }

  AnomaliesCompanion toCompanion(bool nullToAbsent) {
    return AnomaliesCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      ruleCode: Value(ruleCode),
      ruleVersion: Value(ruleVersion),
      fingerprint: Value(fingerprint),
      level: Value(level),
      computedJson: Value(computedJson),
      status: Value(status),
      dismissReason: dismissReason == null && nullToAbsent
          ? const Value.absent()
          : Value(dismissReason),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      hlc: Value(hlc),
      deviceId: Value(deviceId),
    );
  }

  factory Anomaly.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Anomaly(
      id: serializer.fromJson<String>(json['id']),
      vehicleId: serializer.fromJson<String>(json['vehicle_id']),
      ruleCode: serializer.fromJson<String>(json['rule_code']),
      ruleVersion: serializer.fromJson<int>(json['rule_version']),
      fingerprint: serializer.fromJson<String>(json['fingerprint']),
      level: serializer.fromJson<String>(json['level']),
      computedJson: serializer.fromJson<String>(json['computed_json']),
      status: serializer.fromJson<String>(json['status']),
      dismissReason: serializer.fromJson<String?>(json['dismiss_reason']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      deletedAt: serializer.fromJson<int?>(json['deleted_at']),
      hlc: serializer.fromJson<String>(json['hlc']),
      deviceId: serializer.fromJson<String>(json['device_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vehicle_id': serializer.toJson<String>(vehicleId),
      'rule_code': serializer.toJson<String>(ruleCode),
      'rule_version': serializer.toJson<int>(ruleVersion),
      'fingerprint': serializer.toJson<String>(fingerprint),
      'level': serializer.toJson<String>(level),
      'computed_json': serializer.toJson<String>(computedJson),
      'status': serializer.toJson<String>(status),
      'dismiss_reason': serializer.toJson<String?>(dismissReason),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'deleted_at': serializer.toJson<int?>(deletedAt),
      'hlc': serializer.toJson<String>(hlc),
      'device_id': serializer.toJson<String>(deviceId),
    };
  }

  Anomaly copyWith({
    String? id,
    String? vehicleId,
    String? ruleCode,
    int? ruleVersion,
    String? fingerprint,
    String? level,
    String? computedJson,
    String? status,
    Value<String?> dismissReason = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? hlc,
    String? deviceId,
  }) => Anomaly(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    ruleCode: ruleCode ?? this.ruleCode,
    ruleVersion: ruleVersion ?? this.ruleVersion,
    fingerprint: fingerprint ?? this.fingerprint,
    level: level ?? this.level,
    computedJson: computedJson ?? this.computedJson,
    status: status ?? this.status,
    dismissReason: dismissReason.present
        ? dismissReason.value
        : this.dismissReason,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    hlc: hlc ?? this.hlc,
    deviceId: deviceId ?? this.deviceId,
  );
  Anomaly copyWithCompanion(AnomaliesCompanion data) {
    return Anomaly(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      ruleCode: data.ruleCode.present ? data.ruleCode.value : this.ruleCode,
      ruleVersion: data.ruleVersion.present
          ? data.ruleVersion.value
          : this.ruleVersion,
      fingerprint: data.fingerprint.present
          ? data.fingerprint.value
          : this.fingerprint,
      level: data.level.present ? data.level.value : this.level,
      computedJson: data.computedJson.present
          ? data.computedJson.value
          : this.computedJson,
      status: data.status.present ? data.status.value : this.status,
      dismissReason: data.dismissReason.present
          ? data.dismissReason.value
          : this.dismissReason,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Anomaly(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('ruleCode: $ruleCode, ')
          ..write('ruleVersion: $ruleVersion, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('level: $level, ')
          ..write('computedJson: $computedJson, ')
          ..write('status: $status, ')
          ..write('dismissReason: $dismissReason, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    ruleCode,
    ruleVersion,
    fingerprint,
    level,
    computedJson,
    status,
    dismissReason,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Anomaly &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.ruleCode == this.ruleCode &&
          other.ruleVersion == this.ruleVersion &&
          other.fingerprint == this.fingerprint &&
          other.level == this.level &&
          other.computedJson == this.computedJson &&
          other.status == this.status &&
          other.dismissReason == this.dismissReason &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.hlc == this.hlc &&
          other.deviceId == this.deviceId);
}

class AnomaliesCompanion extends UpdateCompanion<Anomaly> {
  final Value<String> id;
  final Value<String> vehicleId;
  final Value<String> ruleCode;
  final Value<int> ruleVersion;
  final Value<String> fingerprint;
  final Value<String> level;
  final Value<String> computedJson;
  final Value<String> status;
  final Value<String?> dismissReason;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> hlc;
  final Value<String> deviceId;
  final Value<int> rowid;
  const AnomaliesCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.ruleCode = const Value.absent(),
    this.ruleVersion = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.level = const Value.absent(),
    this.computedJson = const Value.absent(),
    this.status = const Value.absent(),
    this.dismissReason = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.hlc = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AnomaliesCompanion.insert({
    required String id,
    required String vehicleId,
    required String ruleCode,
    required int ruleVersion,
    required String fingerprint,
    required String level,
    required String computedJson,
    this.status = const Value.absent(),
    this.dismissReason = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String hlc,
    required String deviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       vehicleId = Value(vehicleId),
       ruleCode = Value(ruleCode),
       ruleVersion = Value(ruleVersion),
       fingerprint = Value(fingerprint),
       level = Value(level),
       computedJson = Value(computedJson),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       hlc = Value(hlc),
       deviceId = Value(deviceId);
  static Insertable<Anomaly> custom({
    Expression<String>? id,
    Expression<String>? vehicleId,
    Expression<String>? ruleCode,
    Expression<int>? ruleVersion,
    Expression<String>? fingerprint,
    Expression<String>? level,
    Expression<String>? computedJson,
    Expression<String>? status,
    Expression<String>? dismissReason,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? hlc,
    Expression<String>? deviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (ruleCode != null) 'rule_code': ruleCode,
      if (ruleVersion != null) 'rule_version': ruleVersion,
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (level != null) 'level': level,
      if (computedJson != null) 'computed_json': computedJson,
      if (status != null) 'status': status,
      if (dismissReason != null) 'dismiss_reason': dismissReason,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (hlc != null) 'hlc': hlc,
      if (deviceId != null) 'device_id': deviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AnomaliesCompanion copyWith({
    Value<String>? id,
    Value<String>? vehicleId,
    Value<String>? ruleCode,
    Value<int>? ruleVersion,
    Value<String>? fingerprint,
    Value<String>? level,
    Value<String>? computedJson,
    Value<String>? status,
    Value<String?>? dismissReason,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? hlc,
    Value<String>? deviceId,
    Value<int>? rowid,
  }) {
    return AnomaliesCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      ruleCode: ruleCode ?? this.ruleCode,
      ruleVersion: ruleVersion ?? this.ruleVersion,
      fingerprint: fingerprint ?? this.fingerprint,
      level: level ?? this.level,
      computedJson: computedJson ?? this.computedJson,
      status: status ?? this.status,
      dismissReason: dismissReason ?? this.dismissReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      hlc: hlc ?? this.hlc,
      deviceId: deviceId ?? this.deviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (ruleCode.present) {
      map['rule_code'] = Variable<String>(ruleCode.value);
    }
    if (ruleVersion.present) {
      map['rule_version'] = Variable<int>(ruleVersion.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (computedJson.present) {
      map['computed_json'] = Variable<String>(computedJson.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (dismissReason.present) {
      map['dismiss_reason'] = Variable<String>(dismissReason.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnomaliesCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('ruleCode: $ruleCode, ')
          ..write('ruleVersion: $ruleVersion, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('level: $level, ')
          ..write('computedJson: $computedJson, ')
          ..write('status: $status, ')
          ..write('dismissReason: $dismissReason, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class AnomalyEvidence extends Table
    with TableInfo<AnomalyEvidence, AnomalyEvidenceData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AnomalyEvidence(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _anomalyIdMeta = const VerificationMeta(
    'anomalyId',
  );
  late final GeneratedColumn<String> anomalyId = GeneratedColumn<String>(
    'anomaly_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES anomalies(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES entries(id)',
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (role IN (\'observed\', \'baseline\'))',
  );
  @override
  List<GeneratedColumn> get $columns => [anomalyId, entryId, role];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'anomaly_evidence';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnomalyEvidenceData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('anomaly_id')) {
      context.handle(
        _anomalyIdMeta,
        anomalyId.isAcceptableOrUnknown(data['anomaly_id']!, _anomalyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_anomalyIdMeta);
    }
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {anomalyId, entryId};
  @override
  AnomalyEvidenceData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnomalyEvidenceData(
      anomalyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anomaly_id'],
      )!,
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
    );
  }

  @override
  AnomalyEvidence createAlias(String alias) {
    return AnomalyEvidence(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY (anomaly_id, entry_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class AnomalyEvidenceData extends DataClass
    implements Insertable<AnomalyEvidenceData> {
  final String anomalyId;
  final String entryId;
  final String role;
  const AnomalyEvidenceData({
    required this.anomalyId,
    required this.entryId,
    required this.role,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['anomaly_id'] = Variable<String>(anomalyId);
    map['entry_id'] = Variable<String>(entryId);
    map['role'] = Variable<String>(role);
    return map;
  }

  AnomalyEvidenceCompanion toCompanion(bool nullToAbsent) {
    return AnomalyEvidenceCompanion(
      anomalyId: Value(anomalyId),
      entryId: Value(entryId),
      role: Value(role),
    );
  }

  factory AnomalyEvidenceData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnomalyEvidenceData(
      anomalyId: serializer.fromJson<String>(json['anomaly_id']),
      entryId: serializer.fromJson<String>(json['entry_id']),
      role: serializer.fromJson<String>(json['role']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'anomaly_id': serializer.toJson<String>(anomalyId),
      'entry_id': serializer.toJson<String>(entryId),
      'role': serializer.toJson<String>(role),
    };
  }

  AnomalyEvidenceData copyWith({
    String? anomalyId,
    String? entryId,
    String? role,
  }) => AnomalyEvidenceData(
    anomalyId: anomalyId ?? this.anomalyId,
    entryId: entryId ?? this.entryId,
    role: role ?? this.role,
  );
  AnomalyEvidenceData copyWithCompanion(AnomalyEvidenceCompanion data) {
    return AnomalyEvidenceData(
      anomalyId: data.anomalyId.present ? data.anomalyId.value : this.anomalyId,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      role: data.role.present ? data.role.value : this.role,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnomalyEvidenceData(')
          ..write('anomalyId: $anomalyId, ')
          ..write('entryId: $entryId, ')
          ..write('role: $role')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(anomalyId, entryId, role);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnomalyEvidenceData &&
          other.anomalyId == this.anomalyId &&
          other.entryId == this.entryId &&
          other.role == this.role);
}

class AnomalyEvidenceCompanion extends UpdateCompanion<AnomalyEvidenceData> {
  final Value<String> anomalyId;
  final Value<String> entryId;
  final Value<String> role;
  const AnomalyEvidenceCompanion({
    this.anomalyId = const Value.absent(),
    this.entryId = const Value.absent(),
    this.role = const Value.absent(),
  });
  AnomalyEvidenceCompanion.insert({
    required String anomalyId,
    required String entryId,
    required String role,
  }) : anomalyId = Value(anomalyId),
       entryId = Value(entryId),
       role = Value(role);
  static Insertable<AnomalyEvidenceData> custom({
    Expression<String>? anomalyId,
    Expression<String>? entryId,
    Expression<String>? role,
  }) {
    return RawValuesInsertable({
      if (anomalyId != null) 'anomaly_id': anomalyId,
      if (entryId != null) 'entry_id': entryId,
      if (role != null) 'role': role,
    });
  }

  AnomalyEvidenceCompanion copyWith({
    Value<String>? anomalyId,
    Value<String>? entryId,
    Value<String>? role,
  }) {
    return AnomalyEvidenceCompanion(
      anomalyId: anomalyId ?? this.anomalyId,
      entryId: entryId ?? this.entryId,
      role: role ?? this.role,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (anomalyId.present) {
      map['anomaly_id'] = Variable<String>(anomalyId.value);
    }
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnomalyEvidenceCompanion(')
          ..write('anomalyId: $anomalyId, ')
          ..write('entryId: $entryId, ')
          ..write('role: $role')
          ..write(')'))
        .toString();
  }
}

class MarketComparables extends Table
    with TableInfo<MarketComparables, MarketComparable> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  MarketComparables(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY',
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES vehicles(id)',
  );
  static const VerificationMeta _seenOnMeta = const VerificationMeta('seenOn');
  late final GeneratedColumn<String> seenOn = GeneratedColumn<String>(
    'seen_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (seen_on IS date(seen_on))',
  );
  static const VerificationMeta _priceMinorMeta = const VerificationMeta(
    'priceMinor',
  );
  late final GeneratedColumn<int> priceMinor = GeneratedColumn<int>(
    'price_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (price_minor > 0)',
  );
  static const VerificationMeta _modelYearMeta = const VerificationMeta(
    'modelYear',
  );
  late final GeneratedColumn<int> modelYear = GeneratedColumn<int>(
    'model_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _odometerMMeta = const VerificationMeta(
    'odometerM',
  );
  late final GeneratedColumn<int> odometerM = GeneratedColumn<int>(
    'odometer_m',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _sourceRefMeta = const VerificationMeta(
    'sourceRef',
  );
  late final GeneratedColumn<String> sourceRef = GeneratedColumn<String>(
    'source_ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    seenOn,
    priceMinor,
    modelYear,
    odometerM,
    sourceRef,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'market_comparables';
  @override
  VerificationContext validateIntegrity(
    Insertable<MarketComparable> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('seen_on')) {
      context.handle(
        _seenOnMeta,
        seenOn.isAcceptableOrUnknown(data['seen_on']!, _seenOnMeta),
      );
    } else if (isInserting) {
      context.missing(_seenOnMeta);
    }
    if (data.containsKey('price_minor')) {
      context.handle(
        _priceMinorMeta,
        priceMinor.isAcceptableOrUnknown(data['price_minor']!, _priceMinorMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMinorMeta);
    }
    if (data.containsKey('model_year')) {
      context.handle(
        _modelYearMeta,
        modelYear.isAcceptableOrUnknown(data['model_year']!, _modelYearMeta),
      );
    }
    if (data.containsKey('odometer_m')) {
      context.handle(
        _odometerMMeta,
        odometerM.isAcceptableOrUnknown(data['odometer_m']!, _odometerMMeta),
      );
    }
    if (data.containsKey('source_ref')) {
      context.handle(
        _sourceRefMeta,
        sourceRef.isAcceptableOrUnknown(data['source_ref']!, _sourceRefMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceRefMeta);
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
    if (data.containsKey('hlc')) {
      context.handle(
        _hlcMeta,
        hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta),
      );
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MarketComparable map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MarketComparable(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      seenOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seen_on'],
      )!,
      priceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_minor'],
      )!,
      modelYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}model_year'],
      ),
      odometerM: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}odometer_m'],
      ),
      sourceRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_ref'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      hlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hlc'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
    );
  }

  @override
  MarketComparables createAlias(String alias) {
    return MarketComparables(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class MarketComparable extends DataClass
    implements Insertable<MarketComparable> {
  final String id;
  final String vehicleId;
  final String seenOn;
  final int priceMinor;
  final int? modelYear;
  final int? odometerM;
  final String sourceRef;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String hlc;
  final String deviceId;
  const MarketComparable({
    required this.id,
    required this.vehicleId,
    required this.seenOn,
    required this.priceMinor,
    this.modelYear,
    this.odometerM,
    required this.sourceRef,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.hlc,
    required this.deviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['seen_on'] = Variable<String>(seenOn);
    map['price_minor'] = Variable<int>(priceMinor);
    if (!nullToAbsent || modelYear != null) {
      map['model_year'] = Variable<int>(modelYear);
    }
    if (!nullToAbsent || odometerM != null) {
      map['odometer_m'] = Variable<int>(odometerM);
    }
    map['source_ref'] = Variable<String>(sourceRef);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['hlc'] = Variable<String>(hlc);
    map['device_id'] = Variable<String>(deviceId);
    return map;
  }

  MarketComparablesCompanion toCompanion(bool nullToAbsent) {
    return MarketComparablesCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      seenOn: Value(seenOn),
      priceMinor: Value(priceMinor),
      modelYear: modelYear == null && nullToAbsent
          ? const Value.absent()
          : Value(modelYear),
      odometerM: odometerM == null && nullToAbsent
          ? const Value.absent()
          : Value(odometerM),
      sourceRef: Value(sourceRef),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      hlc: Value(hlc),
      deviceId: Value(deviceId),
    );
  }

  factory MarketComparable.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MarketComparable(
      id: serializer.fromJson<String>(json['id']),
      vehicleId: serializer.fromJson<String>(json['vehicle_id']),
      seenOn: serializer.fromJson<String>(json['seen_on']),
      priceMinor: serializer.fromJson<int>(json['price_minor']),
      modelYear: serializer.fromJson<int?>(json['model_year']),
      odometerM: serializer.fromJson<int?>(json['odometer_m']),
      sourceRef: serializer.fromJson<String>(json['source_ref']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      deletedAt: serializer.fromJson<int?>(json['deleted_at']),
      hlc: serializer.fromJson<String>(json['hlc']),
      deviceId: serializer.fromJson<String>(json['device_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vehicle_id': serializer.toJson<String>(vehicleId),
      'seen_on': serializer.toJson<String>(seenOn),
      'price_minor': serializer.toJson<int>(priceMinor),
      'model_year': serializer.toJson<int?>(modelYear),
      'odometer_m': serializer.toJson<int?>(odometerM),
      'source_ref': serializer.toJson<String>(sourceRef),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'deleted_at': serializer.toJson<int?>(deletedAt),
      'hlc': serializer.toJson<String>(hlc),
      'device_id': serializer.toJson<String>(deviceId),
    };
  }

  MarketComparable copyWith({
    String? id,
    String? vehicleId,
    String? seenOn,
    int? priceMinor,
    Value<int?> modelYear = const Value.absent(),
    Value<int?> odometerM = const Value.absent(),
    String? sourceRef,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? hlc,
    String? deviceId,
  }) => MarketComparable(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    seenOn: seenOn ?? this.seenOn,
    priceMinor: priceMinor ?? this.priceMinor,
    modelYear: modelYear.present ? modelYear.value : this.modelYear,
    odometerM: odometerM.present ? odometerM.value : this.odometerM,
    sourceRef: sourceRef ?? this.sourceRef,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    hlc: hlc ?? this.hlc,
    deviceId: deviceId ?? this.deviceId,
  );
  MarketComparable copyWithCompanion(MarketComparablesCompanion data) {
    return MarketComparable(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      seenOn: data.seenOn.present ? data.seenOn.value : this.seenOn,
      priceMinor: data.priceMinor.present
          ? data.priceMinor.value
          : this.priceMinor,
      modelYear: data.modelYear.present ? data.modelYear.value : this.modelYear,
      odometerM: data.odometerM.present ? data.odometerM.value : this.odometerM,
      sourceRef: data.sourceRef.present ? data.sourceRef.value : this.sourceRef,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MarketComparable(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('seenOn: $seenOn, ')
          ..write('priceMinor: $priceMinor, ')
          ..write('modelYear: $modelYear, ')
          ..write('odometerM: $odometerM, ')
          ..write('sourceRef: $sourceRef, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    seenOn,
    priceMinor,
    modelYear,
    odometerM,
    sourceRef,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MarketComparable &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.seenOn == this.seenOn &&
          other.priceMinor == this.priceMinor &&
          other.modelYear == this.modelYear &&
          other.odometerM == this.odometerM &&
          other.sourceRef == this.sourceRef &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.hlc == this.hlc &&
          other.deviceId == this.deviceId);
}

class MarketComparablesCompanion extends UpdateCompanion<MarketComparable> {
  final Value<String> id;
  final Value<String> vehicleId;
  final Value<String> seenOn;
  final Value<int> priceMinor;
  final Value<int?> modelYear;
  final Value<int?> odometerM;
  final Value<String> sourceRef;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> hlc;
  final Value<String> deviceId;
  final Value<int> rowid;
  const MarketComparablesCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.seenOn = const Value.absent(),
    this.priceMinor = const Value.absent(),
    this.modelYear = const Value.absent(),
    this.odometerM = const Value.absent(),
    this.sourceRef = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.hlc = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MarketComparablesCompanion.insert({
    required String id,
    required String vehicleId,
    required String seenOn,
    required int priceMinor,
    this.modelYear = const Value.absent(),
    this.odometerM = const Value.absent(),
    required String sourceRef,
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String hlc,
    required String deviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       vehicleId = Value(vehicleId),
       seenOn = Value(seenOn),
       priceMinor = Value(priceMinor),
       sourceRef = Value(sourceRef),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       hlc = Value(hlc),
       deviceId = Value(deviceId);
  static Insertable<MarketComparable> custom({
    Expression<String>? id,
    Expression<String>? vehicleId,
    Expression<String>? seenOn,
    Expression<int>? priceMinor,
    Expression<int>? modelYear,
    Expression<int>? odometerM,
    Expression<String>? sourceRef,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? hlc,
    Expression<String>? deviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (seenOn != null) 'seen_on': seenOn,
      if (priceMinor != null) 'price_minor': priceMinor,
      if (modelYear != null) 'model_year': modelYear,
      if (odometerM != null) 'odometer_m': odometerM,
      if (sourceRef != null) 'source_ref': sourceRef,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (hlc != null) 'hlc': hlc,
      if (deviceId != null) 'device_id': deviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MarketComparablesCompanion copyWith({
    Value<String>? id,
    Value<String>? vehicleId,
    Value<String>? seenOn,
    Value<int>? priceMinor,
    Value<int?>? modelYear,
    Value<int?>? odometerM,
    Value<String>? sourceRef,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? hlc,
    Value<String>? deviceId,
    Value<int>? rowid,
  }) {
    return MarketComparablesCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      seenOn: seenOn ?? this.seenOn,
      priceMinor: priceMinor ?? this.priceMinor,
      modelYear: modelYear ?? this.modelYear,
      odometerM: odometerM ?? this.odometerM,
      sourceRef: sourceRef ?? this.sourceRef,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      hlc: hlc ?? this.hlc,
      deviceId: deviceId ?? this.deviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (seenOn.present) {
      map['seen_on'] = Variable<String>(seenOn.value);
    }
    if (priceMinor.present) {
      map['price_minor'] = Variable<int>(priceMinor.value);
    }
    if (modelYear.present) {
      map['model_year'] = Variable<int>(modelYear.value);
    }
    if (odometerM.present) {
      map['odometer_m'] = Variable<int>(odometerM.value);
    }
    if (sourceRef.present) {
      map['source_ref'] = Variable<String>(sourceRef.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MarketComparablesCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('seenOn: $seenOn, ')
          ..write('priceMinor: $priceMinor, ')
          ..write('modelYear: $modelYear, ')
          ..write('odometerM: $odometerM, ')
          ..write('sourceRef: $sourceRef, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Procedures extends Table with TableInfo<Procedures, Procedure> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Procedures(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY',
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK ("action" IN (\'inspect\', \'clean\', \'adjust\', \'lubricate\', \'replace\'))',
  );
  static const VerificationMeta _appliesWhenMeta = const VerificationMeta(
    'appliesWhen',
  );
  late final GeneratedColumn<String> appliesWhen = GeneratedColumn<String>(
    'applies_when',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _isSafetyMeta = const VerificationMeta(
    'isSafety',
  );
  late final GeneratedColumn<int> isSafety = GeneratedColumn<int>(
    'is_safety',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (is_safety IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _isBuiltinMeta = const VerificationMeta(
    'isBuiltin',
  );
  late final GeneratedColumn<int> isBuiltin = GeneratedColumn<int>(
    'is_builtin',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (is_builtin IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    name,
    action,
    appliesWhen,
    isSafety,
    isBuiltin,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'procedures';
  @override
  VerificationContext validateIntegrity(
    Insertable<Procedure> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('applies_when')) {
      context.handle(
        _appliesWhenMeta,
        appliesWhen.isAcceptableOrUnknown(
          data['applies_when']!,
          _appliesWhenMeta,
        ),
      );
    }
    if (data.containsKey('is_safety')) {
      context.handle(
        _isSafetyMeta,
        isSafety.isAcceptableOrUnknown(data['is_safety']!, _isSafetyMeta),
      );
    }
    if (data.containsKey('is_builtin')) {
      context.handle(
        _isBuiltinMeta,
        isBuiltin.isAcceptableOrUnknown(data['is_builtin']!, _isBuiltinMeta),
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
    if (data.containsKey('hlc')) {
      context.handle(
        _hlcMeta,
        hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta),
      );
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Procedure map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Procedure(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      appliesWhen: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}applies_when'],
      ),
      isSafety: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_safety'],
      )!,
      isBuiltin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_builtin'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      hlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hlc'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
    );
  }

  @override
  Procedures createAlias(String alias) {
    return Procedures(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class Procedure extends DataClass implements Insertable<Procedure> {
  final String id;
  final String code;

  /// 'engine_oil', 'air_filter'...
  final String name;
  final String action;
  final String? appliesWhen;

  /// p. ej. final_drive=chain
  final int isSafety;

  /// frenos, llantas, dirección, cadena
  final int isBuiltin;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String hlc;
  final String deviceId;
  const Procedure({
    required this.id,
    required this.code,
    required this.name,
    required this.action,
    this.appliesWhen,
    required this.isSafety,
    required this.isBuiltin,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.hlc,
    required this.deviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['action'] = Variable<String>(action);
    if (!nullToAbsent || appliesWhen != null) {
      map['applies_when'] = Variable<String>(appliesWhen);
    }
    map['is_safety'] = Variable<int>(isSafety);
    map['is_builtin'] = Variable<int>(isBuiltin);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['hlc'] = Variable<String>(hlc);
    map['device_id'] = Variable<String>(deviceId);
    return map;
  }

  ProceduresCompanion toCompanion(bool nullToAbsent) {
    return ProceduresCompanion(
      id: Value(id),
      code: Value(code),
      name: Value(name),
      action: Value(action),
      appliesWhen: appliesWhen == null && nullToAbsent
          ? const Value.absent()
          : Value(appliesWhen),
      isSafety: Value(isSafety),
      isBuiltin: Value(isBuiltin),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      hlc: Value(hlc),
      deviceId: Value(deviceId),
    );
  }

  factory Procedure.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Procedure(
      id: serializer.fromJson<String>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      action: serializer.fromJson<String>(json['action']),
      appliesWhen: serializer.fromJson<String?>(json['applies_when']),
      isSafety: serializer.fromJson<int>(json['is_safety']),
      isBuiltin: serializer.fromJson<int>(json['is_builtin']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      deletedAt: serializer.fromJson<int?>(json['deleted_at']),
      hlc: serializer.fromJson<String>(json['hlc']),
      deviceId: serializer.fromJson<String>(json['device_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'action': serializer.toJson<String>(action),
      'applies_when': serializer.toJson<String?>(appliesWhen),
      'is_safety': serializer.toJson<int>(isSafety),
      'is_builtin': serializer.toJson<int>(isBuiltin),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'deleted_at': serializer.toJson<int?>(deletedAt),
      'hlc': serializer.toJson<String>(hlc),
      'device_id': serializer.toJson<String>(deviceId),
    };
  }

  Procedure copyWith({
    String? id,
    String? code,
    String? name,
    String? action,
    Value<String?> appliesWhen = const Value.absent(),
    int? isSafety,
    int? isBuiltin,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? hlc,
    String? deviceId,
  }) => Procedure(
    id: id ?? this.id,
    code: code ?? this.code,
    name: name ?? this.name,
    action: action ?? this.action,
    appliesWhen: appliesWhen.present ? appliesWhen.value : this.appliesWhen,
    isSafety: isSafety ?? this.isSafety,
    isBuiltin: isBuiltin ?? this.isBuiltin,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    hlc: hlc ?? this.hlc,
    deviceId: deviceId ?? this.deviceId,
  );
  Procedure copyWithCompanion(ProceduresCompanion data) {
    return Procedure(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      action: data.action.present ? data.action.value : this.action,
      appliesWhen: data.appliesWhen.present
          ? data.appliesWhen.value
          : this.appliesWhen,
      isSafety: data.isSafety.present ? data.isSafety.value : this.isSafety,
      isBuiltin: data.isBuiltin.present ? data.isBuiltin.value : this.isBuiltin,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Procedure(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('action: $action, ')
          ..write('appliesWhen: $appliesWhen, ')
          ..write('isSafety: $isSafety, ')
          ..write('isBuiltin: $isBuiltin, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    code,
    name,
    action,
    appliesWhen,
    isSafety,
    isBuiltin,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Procedure &&
          other.id == this.id &&
          other.code == this.code &&
          other.name == this.name &&
          other.action == this.action &&
          other.appliesWhen == this.appliesWhen &&
          other.isSafety == this.isSafety &&
          other.isBuiltin == this.isBuiltin &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.hlc == this.hlc &&
          other.deviceId == this.deviceId);
}

class ProceduresCompanion extends UpdateCompanion<Procedure> {
  final Value<String> id;
  final Value<String> code;
  final Value<String> name;
  final Value<String> action;
  final Value<String?> appliesWhen;
  final Value<int> isSafety;
  final Value<int> isBuiltin;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> hlc;
  final Value<String> deviceId;
  final Value<int> rowid;
  const ProceduresCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.action = const Value.absent(),
    this.appliesWhen = const Value.absent(),
    this.isSafety = const Value.absent(),
    this.isBuiltin = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.hlc = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProceduresCompanion.insert({
    required String id,
    required String code,
    required String name,
    required String action,
    this.appliesWhen = const Value.absent(),
    this.isSafety = const Value.absent(),
    this.isBuiltin = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String hlc,
    required String deviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       code = Value(code),
       name = Value(name),
       action = Value(action),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       hlc = Value(hlc),
       deviceId = Value(deviceId);
  static Insertable<Procedure> custom({
    Expression<String>? id,
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? action,
    Expression<String>? appliesWhen,
    Expression<int>? isSafety,
    Expression<int>? isBuiltin,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? hlc,
    Expression<String>? deviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (action != null) 'action': action,
      if (appliesWhen != null) 'applies_when': appliesWhen,
      if (isSafety != null) 'is_safety': isSafety,
      if (isBuiltin != null) 'is_builtin': isBuiltin,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (hlc != null) 'hlc': hlc,
      if (deviceId != null) 'device_id': deviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProceduresCompanion copyWith({
    Value<String>? id,
    Value<String>? code,
    Value<String>? name,
    Value<String>? action,
    Value<String?>? appliesWhen,
    Value<int>? isSafety,
    Value<int>? isBuiltin,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? hlc,
    Value<String>? deviceId,
    Value<int>? rowid,
  }) {
    return ProceduresCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      action: action ?? this.action,
      appliesWhen: appliesWhen ?? this.appliesWhen,
      isSafety: isSafety ?? this.isSafety,
      isBuiltin: isBuiltin ?? this.isBuiltin,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      hlc: hlc ?? this.hlc,
      deviceId: deviceId ?? this.deviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (appliesWhen.present) {
      map['applies_when'] = Variable<String>(appliesWhen.value);
    }
    if (isSafety.present) {
      map['is_safety'] = Variable<int>(isSafety.value);
    }
    if (isBuiltin.present) {
      map['is_builtin'] = Variable<int>(isBuiltin.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProceduresCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('action: $action, ')
          ..write('appliesWhen: $appliesWhen, ')
          ..write('isSafety: $isSafety, ')
          ..write('isBuiltin: $isBuiltin, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class MaintenanceTasks extends Table
    with TableInfo<MaintenanceTasks, MaintenanceTask> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  MaintenanceTasks(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY',
  );
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES entries(id)',
  );
  static const VerificationMeta _procedureIdMeta = const VerificationMeta(
    'procedureId',
  );
  late final GeneratedColumn<String> procedureId = GeneratedColumn<String>(
    'procedure_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES procedures(id)',
  );
  static const VerificationMeta _findingMeta = const VerificationMeta(
    'finding',
  );
  late final GeneratedColumn<String> finding = GeneratedColumn<String>(
    'finding',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entryId,
    procedureId,
    finding,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'maintenance_tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<MaintenanceTask> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('procedure_id')) {
      context.handle(
        _procedureIdMeta,
        procedureId.isAcceptableOrUnknown(
          data['procedure_id']!,
          _procedureIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_procedureIdMeta);
    }
    if (data.containsKey('finding')) {
      context.handle(
        _findingMeta,
        finding.isAcceptableOrUnknown(data['finding']!, _findingMeta),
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
    if (data.containsKey('hlc')) {
      context.handle(
        _hlcMeta,
        hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta),
      );
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MaintenanceTask map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MaintenanceTask(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      procedureId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}procedure_id'],
      )!,
      finding: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}finding'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      hlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hlc'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
    );
  }

  @override
  MaintenanceTasks createAlias(String alias) {
    return MaintenanceTasks(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class MaintenanceTask extends DataClass implements Insertable<MaintenanceTask> {
  final String id;
  final String entryId;
  final String procedureId;
  final String? finding;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String hlc;
  final String deviceId;
  const MaintenanceTask({
    required this.id,
    required this.entryId,
    required this.procedureId,
    this.finding,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.hlc,
    required this.deviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entry_id'] = Variable<String>(entryId);
    map['procedure_id'] = Variable<String>(procedureId);
    if (!nullToAbsent || finding != null) {
      map['finding'] = Variable<String>(finding);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['hlc'] = Variable<String>(hlc);
    map['device_id'] = Variable<String>(deviceId);
    return map;
  }

  MaintenanceTasksCompanion toCompanion(bool nullToAbsent) {
    return MaintenanceTasksCompanion(
      id: Value(id),
      entryId: Value(entryId),
      procedureId: Value(procedureId),
      finding: finding == null && nullToAbsent
          ? const Value.absent()
          : Value(finding),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      hlc: Value(hlc),
      deviceId: Value(deviceId),
    );
  }

  factory MaintenanceTask.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MaintenanceTask(
      id: serializer.fromJson<String>(json['id']),
      entryId: serializer.fromJson<String>(json['entry_id']),
      procedureId: serializer.fromJson<String>(json['procedure_id']),
      finding: serializer.fromJson<String?>(json['finding']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      deletedAt: serializer.fromJson<int?>(json['deleted_at']),
      hlc: serializer.fromJson<String>(json['hlc']),
      deviceId: serializer.fromJson<String>(json['device_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entry_id': serializer.toJson<String>(entryId),
      'procedure_id': serializer.toJson<String>(procedureId),
      'finding': serializer.toJson<String?>(finding),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'deleted_at': serializer.toJson<int?>(deletedAt),
      'hlc': serializer.toJson<String>(hlc),
      'device_id': serializer.toJson<String>(deviceId),
    };
  }

  MaintenanceTask copyWith({
    String? id,
    String? entryId,
    String? procedureId,
    Value<String?> finding = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? hlc,
    String? deviceId,
  }) => MaintenanceTask(
    id: id ?? this.id,
    entryId: entryId ?? this.entryId,
    procedureId: procedureId ?? this.procedureId,
    finding: finding.present ? finding.value : this.finding,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    hlc: hlc ?? this.hlc,
    deviceId: deviceId ?? this.deviceId,
  );
  MaintenanceTask copyWithCompanion(MaintenanceTasksCompanion data) {
    return MaintenanceTask(
      id: data.id.present ? data.id.value : this.id,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      procedureId: data.procedureId.present
          ? data.procedureId.value
          : this.procedureId,
      finding: data.finding.present ? data.finding.value : this.finding,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceTask(')
          ..write('id: $id, ')
          ..write('entryId: $entryId, ')
          ..write('procedureId: $procedureId, ')
          ..write('finding: $finding, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entryId,
    procedureId,
    finding,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MaintenanceTask &&
          other.id == this.id &&
          other.entryId == this.entryId &&
          other.procedureId == this.procedureId &&
          other.finding == this.finding &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.hlc == this.hlc &&
          other.deviceId == this.deviceId);
}

class MaintenanceTasksCompanion extends UpdateCompanion<MaintenanceTask> {
  final Value<String> id;
  final Value<String> entryId;
  final Value<String> procedureId;
  final Value<String?> finding;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> hlc;
  final Value<String> deviceId;
  final Value<int> rowid;
  const MaintenanceTasksCompanion({
    this.id = const Value.absent(),
    this.entryId = const Value.absent(),
    this.procedureId = const Value.absent(),
    this.finding = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.hlc = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MaintenanceTasksCompanion.insert({
    required String id,
    required String entryId,
    required String procedureId,
    this.finding = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String hlc,
    required String deviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       entryId = Value(entryId),
       procedureId = Value(procedureId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       hlc = Value(hlc),
       deviceId = Value(deviceId);
  static Insertable<MaintenanceTask> custom({
    Expression<String>? id,
    Expression<String>? entryId,
    Expression<String>? procedureId,
    Expression<String>? finding,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? hlc,
    Expression<String>? deviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entryId != null) 'entry_id': entryId,
      if (procedureId != null) 'procedure_id': procedureId,
      if (finding != null) 'finding': finding,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (hlc != null) 'hlc': hlc,
      if (deviceId != null) 'device_id': deviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MaintenanceTasksCompanion copyWith({
    Value<String>? id,
    Value<String>? entryId,
    Value<String>? procedureId,
    Value<String?>? finding,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? hlc,
    Value<String>? deviceId,
    Value<int>? rowid,
  }) {
    return MaintenanceTasksCompanion(
      id: id ?? this.id,
      entryId: entryId ?? this.entryId,
      procedureId: procedureId ?? this.procedureId,
      finding: finding ?? this.finding,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      hlc: hlc ?? this.hlc,
      deviceId: deviceId ?? this.deviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (procedureId.present) {
      map['procedure_id'] = Variable<String>(procedureId.value);
    }
    if (finding.present) {
      map['finding'] = Variable<String>(finding.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceTasksCompanion(')
          ..write('id: $id, ')
          ..write('entryId: $entryId, ')
          ..write('procedureId: $procedureId, ')
          ..write('finding: $finding, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ExpenseCategories extends Table
    with TableInfo<ExpenseCategories, ExpenseCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ExpenseCategories(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _costGroupMeta = const VerificationMeta(
    'costGroup',
  );
  late final GeneratedColumn<String> costGroup = GeneratedColumn<String>(
    'cost_group',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (cost_group IN (\'fuel\', \'maintenance\', \'operation\', \'ownership\'))',
  );
  static const VerificationMeta _isBuiltinMeta = const VerificationMeta(
    'isBuiltin',
  );
  late final GeneratedColumn<int> isBuiltin = GeneratedColumn<int>(
    'is_builtin',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (is_builtin IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [code, name, costGroup, isBuiltin];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expense_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpenseCategory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('cost_group')) {
      context.handle(
        _costGroupMeta,
        costGroup.isAcceptableOrUnknown(data['cost_group']!, _costGroupMeta),
      );
    } else if (isInserting) {
      context.missing(_costGroupMeta);
    }
    if (data.containsKey('is_builtin')) {
      context.handle(
        _isBuiltinMeta,
        isBuiltin.isAcceptableOrUnknown(data['is_builtin']!, _isBuiltinMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  ExpenseCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseCategory(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      costGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cost_group'],
      )!,
      isBuiltin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_builtin'],
      )!,
    );
  }

  @override
  ExpenseCategories createAlias(String alias) {
    return ExpenseCategories(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class ExpenseCategory extends DataClass implements Insertable<ExpenseCategory> {
  final String code;
  final String name;
  final String costGroup;
  final int isBuiltin;
  const ExpenseCategory({
    required this.code,
    required this.name,
    required this.costGroup,
    required this.isBuiltin,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['cost_group'] = Variable<String>(costGroup);
    map['is_builtin'] = Variable<int>(isBuiltin);
    return map;
  }

  ExpenseCategoriesCompanion toCompanion(bool nullToAbsent) {
    return ExpenseCategoriesCompanion(
      code: Value(code),
      name: Value(name),
      costGroup: Value(costGroup),
      isBuiltin: Value(isBuiltin),
    );
  }

  factory ExpenseCategory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseCategory(
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      costGroup: serializer.fromJson<String>(json['cost_group']),
      isBuiltin: serializer.fromJson<int>(json['is_builtin']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'cost_group': serializer.toJson<String>(costGroup),
      'is_builtin': serializer.toJson<int>(isBuiltin),
    };
  }

  ExpenseCategory copyWith({
    String? code,
    String? name,
    String? costGroup,
    int? isBuiltin,
  }) => ExpenseCategory(
    code: code ?? this.code,
    name: name ?? this.name,
    costGroup: costGroup ?? this.costGroup,
    isBuiltin: isBuiltin ?? this.isBuiltin,
  );
  ExpenseCategory copyWithCompanion(ExpenseCategoriesCompanion data) {
    return ExpenseCategory(
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      costGroup: data.costGroup.present ? data.costGroup.value : this.costGroup,
      isBuiltin: data.isBuiltin.present ? data.isBuiltin.value : this.isBuiltin,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseCategory(')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('costGroup: $costGroup, ')
          ..write('isBuiltin: $isBuiltin')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(code, name, costGroup, isBuiltin);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseCategory &&
          other.code == this.code &&
          other.name == this.name &&
          other.costGroup == this.costGroup &&
          other.isBuiltin == this.isBuiltin);
}

class ExpenseCategoriesCompanion extends UpdateCompanion<ExpenseCategory> {
  final Value<String> code;
  final Value<String> name;
  final Value<String> costGroup;
  final Value<int> isBuiltin;
  final Value<int> rowid;
  const ExpenseCategoriesCompanion({
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.costGroup = const Value.absent(),
    this.isBuiltin = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpenseCategoriesCompanion.insert({
    required String code,
    required String name,
    required String costGroup,
    this.isBuiltin = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : code = Value(code),
       name = Value(name),
       costGroup = Value(costGroup);
  static Insertable<ExpenseCategory> custom({
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? costGroup,
    Expression<int>? isBuiltin,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (costGroup != null) 'cost_group': costGroup,
      if (isBuiltin != null) 'is_builtin': isBuiltin,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExpenseCategoriesCompanion copyWith({
    Value<String>? code,
    Value<String>? name,
    Value<String>? costGroup,
    Value<int>? isBuiltin,
    Value<int>? rowid,
  }) {
    return ExpenseCategoriesCompanion(
      code: code ?? this.code,
      name: name ?? this.name,
      costGroup: costGroup ?? this.costGroup,
      isBuiltin: isBuiltin ?? this.isBuiltin,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (costGroup.present) {
      map['cost_group'] = Variable<String>(costGroup.value);
    }
    if (isBuiltin.present) {
      map['is_builtin'] = Variable<int>(isBuiltin.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseCategoriesCompanion(')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('costGroup: $costGroup, ')
          ..write('isBuiltin: $isBuiltin, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CostLines extends Table with TableInfo<CostLines, CostLine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CostLines(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY',
  );
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES entries(id)',
  );
  static const VerificationMeta _categoryCodeMeta = const VerificationMeta(
    'categoryCode',
  );
  late final GeneratedColumn<String> categoryCode = GeneratedColumn<String>(
    'category_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES expense_categories(code)',
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta(
    'amountMinor',
  );
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _isRefundMeta = const VerificationMeta(
    'isRefund',
  );
  late final GeneratedColumn<int> isRefund = GeneratedColumn<int>(
    'is_refund',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (is_refund IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _recurrenceMeta = const VerificationMeta(
    'recurrence',
  );
  late final GeneratedColumn<String> recurrence = GeneratedColumn<String>(
    'recurrence',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT \'recurring\' CHECK (recurrence IN (\'recurring\', \'extraordinary\'))',
    defaultValue: const CustomExpression('\'recurring\''),
  );
  static const VerificationMeta _accrualFromMeta = const VerificationMeta(
    'accrualFrom',
  );
  late final GeneratedColumn<String> accrualFrom = GeneratedColumn<String>(
    'accrual_from',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (accrual_from IS date(accrual_from))',
  );
  static const VerificationMeta _accrualToMeta = const VerificationMeta(
    'accrualTo',
  );
  late final GeneratedColumn<String> accrualTo = GeneratedColumn<String>(
    'accrual_to',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (accrual_to IS date(accrual_to))',
  );
  static const VerificationMeta _accrualDistanceMMeta = const VerificationMeta(
    'accrualDistanceM',
  );
  late final GeneratedColumn<int> accrualDistanceM = GeneratedColumn<int>(
    'accrual_distance_m',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (accrual_distance_m > 0)',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entryId,
    categoryCode,
    description,
    amountMinor,
    isRefund,
    recurrence,
    accrualFrom,
    accrualTo,
    accrualDistanceM,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cost_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<CostLine> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('category_code')) {
      context.handle(
        _categoryCodeMeta,
        categoryCode.isAcceptableOrUnknown(
          data['category_code']!,
          _categoryCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryCodeMeta);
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
    if (data.containsKey('amount_minor')) {
      context.handle(
        _amountMinorMeta,
        amountMinor.isAcceptableOrUnknown(
          data['amount_minor']!,
          _amountMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('is_refund')) {
      context.handle(
        _isRefundMeta,
        isRefund.isAcceptableOrUnknown(data['is_refund']!, _isRefundMeta),
      );
    }
    if (data.containsKey('recurrence')) {
      context.handle(
        _recurrenceMeta,
        recurrence.isAcceptableOrUnknown(data['recurrence']!, _recurrenceMeta),
      );
    }
    if (data.containsKey('accrual_from')) {
      context.handle(
        _accrualFromMeta,
        accrualFrom.isAcceptableOrUnknown(
          data['accrual_from']!,
          _accrualFromMeta,
        ),
      );
    }
    if (data.containsKey('accrual_to')) {
      context.handle(
        _accrualToMeta,
        accrualTo.isAcceptableOrUnknown(data['accrual_to']!, _accrualToMeta),
      );
    }
    if (data.containsKey('accrual_distance_m')) {
      context.handle(
        _accrualDistanceMMeta,
        accrualDistanceM.isAcceptableOrUnknown(
          data['accrual_distance_m']!,
          _accrualDistanceMMeta,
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
    if (data.containsKey('hlc')) {
      context.handle(
        _hlcMeta,
        hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta),
      );
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CostLine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CostLine(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      categoryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_code'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      isRefund: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_refund'],
      )!,
      recurrence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recurrence'],
      )!,
      accrualFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accrual_from'],
      ),
      accrualTo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accrual_to'],
      ),
      accrualDistanceM: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}accrual_distance_m'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      hlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hlc'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
    );
  }

  @override
  CostLines createAlias(String alias) {
    return CostLines(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'CHECK ((is_refund = 0 AND amount_minor >= 0) OR (is_refund = 1 AND amount_minor < 0))',
    'CHECK ((accrual_from IS NULL) = (accrual_to IS NULL))',
    'CHECK (accrual_from IS NULL OR accrual_to > accrual_from)',
    'CHECK (accrual_from IS NULL OR accrual_distance_m IS NULL)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class CostLine extends DataClass implements Insertable<CostLine> {
  final String id;
  final String entryId;
  final String categoryCode;
  final String? description;
  final int amountMinor;
  final int isRefund;
  final String recurrence;
  final String? accrualFrom;

  /// prorrateo por tiempo: [from, to)
  final String? accrualTo;
  final int? accrualDistanceM;

  /// prorrateo por distancia
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String hlc;
  final String deviceId;
  const CostLine({
    required this.id,
    required this.entryId,
    required this.categoryCode,
    this.description,
    required this.amountMinor,
    required this.isRefund,
    required this.recurrence,
    this.accrualFrom,
    this.accrualTo,
    this.accrualDistanceM,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.hlc,
    required this.deviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entry_id'] = Variable<String>(entryId);
    map['category_code'] = Variable<String>(categoryCode);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['amount_minor'] = Variable<int>(amountMinor);
    map['is_refund'] = Variable<int>(isRefund);
    map['recurrence'] = Variable<String>(recurrence);
    if (!nullToAbsent || accrualFrom != null) {
      map['accrual_from'] = Variable<String>(accrualFrom);
    }
    if (!nullToAbsent || accrualTo != null) {
      map['accrual_to'] = Variable<String>(accrualTo);
    }
    if (!nullToAbsent || accrualDistanceM != null) {
      map['accrual_distance_m'] = Variable<int>(accrualDistanceM);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['hlc'] = Variable<String>(hlc);
    map['device_id'] = Variable<String>(deviceId);
    return map;
  }

  CostLinesCompanion toCompanion(bool nullToAbsent) {
    return CostLinesCompanion(
      id: Value(id),
      entryId: Value(entryId),
      categoryCode: Value(categoryCode),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      amountMinor: Value(amountMinor),
      isRefund: Value(isRefund),
      recurrence: Value(recurrence),
      accrualFrom: accrualFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(accrualFrom),
      accrualTo: accrualTo == null && nullToAbsent
          ? const Value.absent()
          : Value(accrualTo),
      accrualDistanceM: accrualDistanceM == null && nullToAbsent
          ? const Value.absent()
          : Value(accrualDistanceM),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      hlc: Value(hlc),
      deviceId: Value(deviceId),
    );
  }

  factory CostLine.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CostLine(
      id: serializer.fromJson<String>(json['id']),
      entryId: serializer.fromJson<String>(json['entry_id']),
      categoryCode: serializer.fromJson<String>(json['category_code']),
      description: serializer.fromJson<String?>(json['description']),
      amountMinor: serializer.fromJson<int>(json['amount_minor']),
      isRefund: serializer.fromJson<int>(json['is_refund']),
      recurrence: serializer.fromJson<String>(json['recurrence']),
      accrualFrom: serializer.fromJson<String?>(json['accrual_from']),
      accrualTo: serializer.fromJson<String?>(json['accrual_to']),
      accrualDistanceM: serializer.fromJson<int?>(json['accrual_distance_m']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      deletedAt: serializer.fromJson<int?>(json['deleted_at']),
      hlc: serializer.fromJson<String>(json['hlc']),
      deviceId: serializer.fromJson<String>(json['device_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entry_id': serializer.toJson<String>(entryId),
      'category_code': serializer.toJson<String>(categoryCode),
      'description': serializer.toJson<String?>(description),
      'amount_minor': serializer.toJson<int>(amountMinor),
      'is_refund': serializer.toJson<int>(isRefund),
      'recurrence': serializer.toJson<String>(recurrence),
      'accrual_from': serializer.toJson<String?>(accrualFrom),
      'accrual_to': serializer.toJson<String?>(accrualTo),
      'accrual_distance_m': serializer.toJson<int?>(accrualDistanceM),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'deleted_at': serializer.toJson<int?>(deletedAt),
      'hlc': serializer.toJson<String>(hlc),
      'device_id': serializer.toJson<String>(deviceId),
    };
  }

  CostLine copyWith({
    String? id,
    String? entryId,
    String? categoryCode,
    Value<String?> description = const Value.absent(),
    int? amountMinor,
    int? isRefund,
    String? recurrence,
    Value<String?> accrualFrom = const Value.absent(),
    Value<String?> accrualTo = const Value.absent(),
    Value<int?> accrualDistanceM = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? hlc,
    String? deviceId,
  }) => CostLine(
    id: id ?? this.id,
    entryId: entryId ?? this.entryId,
    categoryCode: categoryCode ?? this.categoryCode,
    description: description.present ? description.value : this.description,
    amountMinor: amountMinor ?? this.amountMinor,
    isRefund: isRefund ?? this.isRefund,
    recurrence: recurrence ?? this.recurrence,
    accrualFrom: accrualFrom.present ? accrualFrom.value : this.accrualFrom,
    accrualTo: accrualTo.present ? accrualTo.value : this.accrualTo,
    accrualDistanceM: accrualDistanceM.present
        ? accrualDistanceM.value
        : this.accrualDistanceM,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    hlc: hlc ?? this.hlc,
    deviceId: deviceId ?? this.deviceId,
  );
  CostLine copyWithCompanion(CostLinesCompanion data) {
    return CostLine(
      id: data.id.present ? data.id.value : this.id,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      categoryCode: data.categoryCode.present
          ? data.categoryCode.value
          : this.categoryCode,
      description: data.description.present
          ? data.description.value
          : this.description,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      isRefund: data.isRefund.present ? data.isRefund.value : this.isRefund,
      recurrence: data.recurrence.present
          ? data.recurrence.value
          : this.recurrence,
      accrualFrom: data.accrualFrom.present
          ? data.accrualFrom.value
          : this.accrualFrom,
      accrualTo: data.accrualTo.present ? data.accrualTo.value : this.accrualTo,
      accrualDistanceM: data.accrualDistanceM.present
          ? data.accrualDistanceM.value
          : this.accrualDistanceM,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CostLine(')
          ..write('id: $id, ')
          ..write('entryId: $entryId, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('description: $description, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('isRefund: $isRefund, ')
          ..write('recurrence: $recurrence, ')
          ..write('accrualFrom: $accrualFrom, ')
          ..write('accrualTo: $accrualTo, ')
          ..write('accrualDistanceM: $accrualDistanceM, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entryId,
    categoryCode,
    description,
    amountMinor,
    isRefund,
    recurrence,
    accrualFrom,
    accrualTo,
    accrualDistanceM,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CostLine &&
          other.id == this.id &&
          other.entryId == this.entryId &&
          other.categoryCode == this.categoryCode &&
          other.description == this.description &&
          other.amountMinor == this.amountMinor &&
          other.isRefund == this.isRefund &&
          other.recurrence == this.recurrence &&
          other.accrualFrom == this.accrualFrom &&
          other.accrualTo == this.accrualTo &&
          other.accrualDistanceM == this.accrualDistanceM &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.hlc == this.hlc &&
          other.deviceId == this.deviceId);
}

class CostLinesCompanion extends UpdateCompanion<CostLine> {
  final Value<String> id;
  final Value<String> entryId;
  final Value<String> categoryCode;
  final Value<String?> description;
  final Value<int> amountMinor;
  final Value<int> isRefund;
  final Value<String> recurrence;
  final Value<String?> accrualFrom;
  final Value<String?> accrualTo;
  final Value<int?> accrualDistanceM;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> hlc;
  final Value<String> deviceId;
  final Value<int> rowid;
  const CostLinesCompanion({
    this.id = const Value.absent(),
    this.entryId = const Value.absent(),
    this.categoryCode = const Value.absent(),
    this.description = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.isRefund = const Value.absent(),
    this.recurrence = const Value.absent(),
    this.accrualFrom = const Value.absent(),
    this.accrualTo = const Value.absent(),
    this.accrualDistanceM = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.hlc = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CostLinesCompanion.insert({
    required String id,
    required String entryId,
    required String categoryCode,
    this.description = const Value.absent(),
    required int amountMinor,
    this.isRefund = const Value.absent(),
    this.recurrence = const Value.absent(),
    this.accrualFrom = const Value.absent(),
    this.accrualTo = const Value.absent(),
    this.accrualDistanceM = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String hlc,
    required String deviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       entryId = Value(entryId),
       categoryCode = Value(categoryCode),
       amountMinor = Value(amountMinor),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       hlc = Value(hlc),
       deviceId = Value(deviceId);
  static Insertable<CostLine> custom({
    Expression<String>? id,
    Expression<String>? entryId,
    Expression<String>? categoryCode,
    Expression<String>? description,
    Expression<int>? amountMinor,
    Expression<int>? isRefund,
    Expression<String>? recurrence,
    Expression<String>? accrualFrom,
    Expression<String>? accrualTo,
    Expression<int>? accrualDistanceM,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? hlc,
    Expression<String>? deviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entryId != null) 'entry_id': entryId,
      if (categoryCode != null) 'category_code': categoryCode,
      if (description != null) 'description': description,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (isRefund != null) 'is_refund': isRefund,
      if (recurrence != null) 'recurrence': recurrence,
      if (accrualFrom != null) 'accrual_from': accrualFrom,
      if (accrualTo != null) 'accrual_to': accrualTo,
      if (accrualDistanceM != null) 'accrual_distance_m': accrualDistanceM,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (hlc != null) 'hlc': hlc,
      if (deviceId != null) 'device_id': deviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CostLinesCompanion copyWith({
    Value<String>? id,
    Value<String>? entryId,
    Value<String>? categoryCode,
    Value<String?>? description,
    Value<int>? amountMinor,
    Value<int>? isRefund,
    Value<String>? recurrence,
    Value<String?>? accrualFrom,
    Value<String?>? accrualTo,
    Value<int?>? accrualDistanceM,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? hlc,
    Value<String>? deviceId,
    Value<int>? rowid,
  }) {
    return CostLinesCompanion(
      id: id ?? this.id,
      entryId: entryId ?? this.entryId,
      categoryCode: categoryCode ?? this.categoryCode,
      description: description ?? this.description,
      amountMinor: amountMinor ?? this.amountMinor,
      isRefund: isRefund ?? this.isRefund,
      recurrence: recurrence ?? this.recurrence,
      accrualFrom: accrualFrom ?? this.accrualFrom,
      accrualTo: accrualTo ?? this.accrualTo,
      accrualDistanceM: accrualDistanceM ?? this.accrualDistanceM,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      hlc: hlc ?? this.hlc,
      deviceId: deviceId ?? this.deviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (categoryCode.present) {
      map['category_code'] = Variable<String>(categoryCode.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (isRefund.present) {
      map['is_refund'] = Variable<int>(isRefund.value);
    }
    if (recurrence.present) {
      map['recurrence'] = Variable<String>(recurrence.value);
    }
    if (accrualFrom.present) {
      map['accrual_from'] = Variable<String>(accrualFrom.value);
    }
    if (accrualTo.present) {
      map['accrual_to'] = Variable<String>(accrualTo.value);
    }
    if (accrualDistanceM.present) {
      map['accrual_distance_m'] = Variable<int>(accrualDistanceM.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CostLinesCompanion(')
          ..write('id: $id, ')
          ..write('entryId: $entryId, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('description: $description, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('isRefund: $isRefund, ')
          ..write('recurrence: $recurrence, ')
          ..write('accrualFrom: $accrualFrom, ')
          ..write('accrualTo: $accrualTo, ')
          ..write('accrualDistanceM: $accrualDistanceM, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class PartUsages extends Table with TableInfo<PartUsages, PartUsage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PartUsages(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY',
  );
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES entries(id)',
  );
  static const VerificationMeta _partKeyMeta = const VerificationMeta(
    'partKey',
  );
  late final GeneratedColumn<String> partKey = GeneratedColumn<String>(
    'part_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<String> position = GeneratedColumn<String>(
    'position',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1 CHECK (quantity > 0)',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'unit\'',
    defaultValue: const CustomExpression('\'unit\''),
  );
  static const VerificationMeta _costLineIdMeta = const VerificationMeta(
    'costLineId',
  );
  late final GeneratedColumn<String> costLineId = GeneratedColumn<String>(
    'cost_line_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES cost_lines(id)',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entryId,
    partKey,
    position,
    name,
    brand,
    reference,
    quantity,
    unit,
    costLineId,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'part_usages';
  @override
  VerificationContext validateIntegrity(
    Insertable<PartUsage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('part_key')) {
      context.handle(
        _partKeyMeta,
        partKey.isAcceptableOrUnknown(data['part_key']!, _partKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_partKeyMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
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
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('cost_line_id')) {
      context.handle(
        _costLineIdMeta,
        costLineId.isAcceptableOrUnknown(
          data['cost_line_id']!,
          _costLineIdMeta,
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
    if (data.containsKey('hlc')) {
      context.handle(
        _hlcMeta,
        hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta),
      );
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PartUsage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PartUsage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      partKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}part_key'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}position'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      ),
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      ),
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      costLineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cost_line_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      hlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hlc'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
    );
  }

  @override
  PartUsages createAlias(String alias) {
    return PartUsages(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class PartUsage extends DataClass implements Insertable<PartUsage> {
  final String id;
  final String entryId;
  final String partKey;

  /// clave normalizada para detectar reincidencia
  final String? position;

  /// 'front', 'rear', 'left'...
  final String name;
  final String? brand;
  final String? reference;
  final double quantity;
  final String unit;

  /// 'unit', 'ml', 'g'
  final String? costLineId;

  /// el dinero vive en cost_lines, no aquí
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String hlc;
  final String deviceId;
  const PartUsage({
    required this.id,
    required this.entryId,
    required this.partKey,
    this.position,
    required this.name,
    this.brand,
    this.reference,
    required this.quantity,
    required this.unit,
    this.costLineId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.hlc,
    required this.deviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entry_id'] = Variable<String>(entryId);
    map['part_key'] = Variable<String>(partKey);
    if (!nullToAbsent || position != null) {
      map['position'] = Variable<String>(position);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || brand != null) {
      map['brand'] = Variable<String>(brand);
    }
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    map['quantity'] = Variable<double>(quantity);
    map['unit'] = Variable<String>(unit);
    if (!nullToAbsent || costLineId != null) {
      map['cost_line_id'] = Variable<String>(costLineId);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['hlc'] = Variable<String>(hlc);
    map['device_id'] = Variable<String>(deviceId);
    return map;
  }

  PartUsagesCompanion toCompanion(bool nullToAbsent) {
    return PartUsagesCompanion(
      id: Value(id),
      entryId: Value(entryId),
      partKey: Value(partKey),
      position: position == null && nullToAbsent
          ? const Value.absent()
          : Value(position),
      name: Value(name),
      brand: brand == null && nullToAbsent
          ? const Value.absent()
          : Value(brand),
      reference: reference == null && nullToAbsent
          ? const Value.absent()
          : Value(reference),
      quantity: Value(quantity),
      unit: Value(unit),
      costLineId: costLineId == null && nullToAbsent
          ? const Value.absent()
          : Value(costLineId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      hlc: Value(hlc),
      deviceId: Value(deviceId),
    );
  }

  factory PartUsage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PartUsage(
      id: serializer.fromJson<String>(json['id']),
      entryId: serializer.fromJson<String>(json['entry_id']),
      partKey: serializer.fromJson<String>(json['part_key']),
      position: serializer.fromJson<String?>(json['position']),
      name: serializer.fromJson<String>(json['name']),
      brand: serializer.fromJson<String?>(json['brand']),
      reference: serializer.fromJson<String?>(json['reference']),
      quantity: serializer.fromJson<double>(json['quantity']),
      unit: serializer.fromJson<String>(json['unit']),
      costLineId: serializer.fromJson<String?>(json['cost_line_id']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      deletedAt: serializer.fromJson<int?>(json['deleted_at']),
      hlc: serializer.fromJson<String>(json['hlc']),
      deviceId: serializer.fromJson<String>(json['device_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entry_id': serializer.toJson<String>(entryId),
      'part_key': serializer.toJson<String>(partKey),
      'position': serializer.toJson<String?>(position),
      'name': serializer.toJson<String>(name),
      'brand': serializer.toJson<String?>(brand),
      'reference': serializer.toJson<String?>(reference),
      'quantity': serializer.toJson<double>(quantity),
      'unit': serializer.toJson<String>(unit),
      'cost_line_id': serializer.toJson<String?>(costLineId),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'deleted_at': serializer.toJson<int?>(deletedAt),
      'hlc': serializer.toJson<String>(hlc),
      'device_id': serializer.toJson<String>(deviceId),
    };
  }

  PartUsage copyWith({
    String? id,
    String? entryId,
    String? partKey,
    Value<String?> position = const Value.absent(),
    String? name,
    Value<String?> brand = const Value.absent(),
    Value<String?> reference = const Value.absent(),
    double? quantity,
    String? unit,
    Value<String?> costLineId = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? hlc,
    String? deviceId,
  }) => PartUsage(
    id: id ?? this.id,
    entryId: entryId ?? this.entryId,
    partKey: partKey ?? this.partKey,
    position: position.present ? position.value : this.position,
    name: name ?? this.name,
    brand: brand.present ? brand.value : this.brand,
    reference: reference.present ? reference.value : this.reference,
    quantity: quantity ?? this.quantity,
    unit: unit ?? this.unit,
    costLineId: costLineId.present ? costLineId.value : this.costLineId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    hlc: hlc ?? this.hlc,
    deviceId: deviceId ?? this.deviceId,
  );
  PartUsage copyWithCompanion(PartUsagesCompanion data) {
    return PartUsage(
      id: data.id.present ? data.id.value : this.id,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      partKey: data.partKey.present ? data.partKey.value : this.partKey,
      position: data.position.present ? data.position.value : this.position,
      name: data.name.present ? data.name.value : this.name,
      brand: data.brand.present ? data.brand.value : this.brand,
      reference: data.reference.present ? data.reference.value : this.reference,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unit: data.unit.present ? data.unit.value : this.unit,
      costLineId: data.costLineId.present
          ? data.costLineId.value
          : this.costLineId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PartUsage(')
          ..write('id: $id, ')
          ..write('entryId: $entryId, ')
          ..write('partKey: $partKey, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('reference: $reference, ')
          ..write('quantity: $quantity, ')
          ..write('unit: $unit, ')
          ..write('costLineId: $costLineId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entryId,
    partKey,
    position,
    name,
    brand,
    reference,
    quantity,
    unit,
    costLineId,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PartUsage &&
          other.id == this.id &&
          other.entryId == this.entryId &&
          other.partKey == this.partKey &&
          other.position == this.position &&
          other.name == this.name &&
          other.brand == this.brand &&
          other.reference == this.reference &&
          other.quantity == this.quantity &&
          other.unit == this.unit &&
          other.costLineId == this.costLineId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.hlc == this.hlc &&
          other.deviceId == this.deviceId);
}

class PartUsagesCompanion extends UpdateCompanion<PartUsage> {
  final Value<String> id;
  final Value<String> entryId;
  final Value<String> partKey;
  final Value<String?> position;
  final Value<String> name;
  final Value<String?> brand;
  final Value<String?> reference;
  final Value<double> quantity;
  final Value<String> unit;
  final Value<String?> costLineId;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> hlc;
  final Value<String> deviceId;
  final Value<int> rowid;
  const PartUsagesCompanion({
    this.id = const Value.absent(),
    this.entryId = const Value.absent(),
    this.partKey = const Value.absent(),
    this.position = const Value.absent(),
    this.name = const Value.absent(),
    this.brand = const Value.absent(),
    this.reference = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unit = const Value.absent(),
    this.costLineId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.hlc = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PartUsagesCompanion.insert({
    required String id,
    required String entryId,
    required String partKey,
    this.position = const Value.absent(),
    required String name,
    this.brand = const Value.absent(),
    this.reference = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unit = const Value.absent(),
    this.costLineId = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String hlc,
    required String deviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       entryId = Value(entryId),
       partKey = Value(partKey),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       hlc = Value(hlc),
       deviceId = Value(deviceId);
  static Insertable<PartUsage> custom({
    Expression<String>? id,
    Expression<String>? entryId,
    Expression<String>? partKey,
    Expression<String>? position,
    Expression<String>? name,
    Expression<String>? brand,
    Expression<String>? reference,
    Expression<double>? quantity,
    Expression<String>? unit,
    Expression<String>? costLineId,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? hlc,
    Expression<String>? deviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entryId != null) 'entry_id': entryId,
      if (partKey != null) 'part_key': partKey,
      if (position != null) 'position': position,
      if (name != null) 'name': name,
      if (brand != null) 'brand': brand,
      if (reference != null) 'reference': reference,
      if (quantity != null) 'quantity': quantity,
      if (unit != null) 'unit': unit,
      if (costLineId != null) 'cost_line_id': costLineId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (hlc != null) 'hlc': hlc,
      if (deviceId != null) 'device_id': deviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PartUsagesCompanion copyWith({
    Value<String>? id,
    Value<String>? entryId,
    Value<String>? partKey,
    Value<String?>? position,
    Value<String>? name,
    Value<String?>? brand,
    Value<String?>? reference,
    Value<double>? quantity,
    Value<String>? unit,
    Value<String?>? costLineId,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? hlc,
    Value<String>? deviceId,
    Value<int>? rowid,
  }) {
    return PartUsagesCompanion(
      id: id ?? this.id,
      entryId: entryId ?? this.entryId,
      partKey: partKey ?? this.partKey,
      position: position ?? this.position,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      reference: reference ?? this.reference,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      costLineId: costLineId ?? this.costLineId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      hlc: hlc ?? this.hlc,
      deviceId: deviceId ?? this.deviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (partKey.present) {
      map['part_key'] = Variable<String>(partKey.value);
    }
    if (position.present) {
      map['position'] = Variable<String>(position.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (costLineId.present) {
      map['cost_line_id'] = Variable<String>(costLineId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PartUsagesCompanion(')
          ..write('id: $id, ')
          ..write('entryId: $entryId, ')
          ..write('partKey: $partKey, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('reference: $reference, ')
          ..write('quantity: $quantity, ')
          ..write('unit: $unit, ')
          ..write('costLineId: $costLineId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class MaintenancePlans extends Table
    with TableInfo<MaintenancePlans, MaintenancePlan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  MaintenancePlans(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY',
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES vehicles(id)',
  );
  static const VerificationMeta _procedureIdMeta = const VerificationMeta(
    'procedureId',
  );
  late final GeneratedColumn<String> procedureId = GeneratedColumn<String>(
    'procedure_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES procedures(id)',
  );
  static const VerificationMeta _intervalMMeta = const VerificationMeta(
    'intervalM',
  );
  late final GeneratedColumn<int> intervalM = GeneratedColumn<int>(
    'interval_m',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (interval_m > 0)',
  );
  static const VerificationMeta _intervalTimeNMeta = const VerificationMeta(
    'intervalTimeN',
  );
  late final GeneratedColumn<int> intervalTimeN = GeneratedColumn<int>(
    'interval_time_n',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (interval_time_n > 0)',
  );
  static const VerificationMeta _intervalTimeUnitMeta = const VerificationMeta(
    'intervalTimeUnit',
  );
  late final GeneratedColumn<String> intervalTimeUnit = GeneratedColumn<String>(
    'interval_time_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'CHECK (interval_time_unit IN (\'day\', \'week\', \'month\', \'year\'))',
  );
  static const VerificationMeta _combineMeta = const VerificationMeta(
    'combine',
  );
  late final GeneratedColumn<String> combine = GeneratedColumn<String>(
    'combine',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT \'first\' CHECK (combine IN (\'first\', \'last\'))',
    defaultValue: const CustomExpression('\'first\''),
  );
  static const VerificationMeta _leadMMeta = const VerificationMeta('leadM');
  late final GeneratedColumn<int> leadM = GeneratedColumn<int>(
    'lead_m',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 200000 CHECK (lead_m >= 0)',
    defaultValue: const CustomExpression('200000'),
  );
  static const VerificationMeta _leadDaysMeta = const VerificationMeta(
    'leadDays',
  );
  late final GeneratedColumn<int> leadDays = GeneratedColumn<int>(
    'lead_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 15 CHECK (lead_days >= 0)',
    defaultValue: const CustomExpression('15'),
  );
  static const VerificationMeta _baselineOnMeta = const VerificationMeta(
    'baselineOn',
  );
  late final GeneratedColumn<String> baselineOn = GeneratedColumn<String>(
    'baseline_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (baseline_on IS date(baseline_on))',
  );
  static const VerificationMeta _baselineTotalMMeta = const VerificationMeta(
    'baselineTotalM',
  );
  late final GeneratedColumn<int> baselineTotalM = GeneratedColumn<int>(
    'baseline_total_m',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (baseline_total_m >= 0)',
  );
  static const VerificationMeta _sourceKindMeta = const VerificationMeta(
    'sourceKind',
  );
  late final GeneratedColumn<String> sourceKind = GeneratedColumn<String>(
    'source_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (source_kind IN (\'manual\', \'user\', \'generic\'))',
  );
  static const VerificationMeta _sourceRefMeta = const VerificationMeta(
    'sourceRef',
  );
  late final GeneratedColumn<String> sourceRef = GeneratedColumn<String>(
    'source_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  late final GeneratedColumn<int> isActive = GeneratedColumn<int>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1))',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    procedureId,
    intervalM,
    intervalTimeN,
    intervalTimeUnit,
    combine,
    leadM,
    leadDays,
    baselineOn,
    baselineTotalM,
    sourceKind,
    sourceRef,
    isActive,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'maintenance_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<MaintenancePlan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('procedure_id')) {
      context.handle(
        _procedureIdMeta,
        procedureId.isAcceptableOrUnknown(
          data['procedure_id']!,
          _procedureIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_procedureIdMeta);
    }
    if (data.containsKey('interval_m')) {
      context.handle(
        _intervalMMeta,
        intervalM.isAcceptableOrUnknown(data['interval_m']!, _intervalMMeta),
      );
    }
    if (data.containsKey('interval_time_n')) {
      context.handle(
        _intervalTimeNMeta,
        intervalTimeN.isAcceptableOrUnknown(
          data['interval_time_n']!,
          _intervalTimeNMeta,
        ),
      );
    }
    if (data.containsKey('interval_time_unit')) {
      context.handle(
        _intervalTimeUnitMeta,
        intervalTimeUnit.isAcceptableOrUnknown(
          data['interval_time_unit']!,
          _intervalTimeUnitMeta,
        ),
      );
    }
    if (data.containsKey('combine')) {
      context.handle(
        _combineMeta,
        combine.isAcceptableOrUnknown(data['combine']!, _combineMeta),
      );
    }
    if (data.containsKey('lead_m')) {
      context.handle(
        _leadMMeta,
        leadM.isAcceptableOrUnknown(data['lead_m']!, _leadMMeta),
      );
    }
    if (data.containsKey('lead_days')) {
      context.handle(
        _leadDaysMeta,
        leadDays.isAcceptableOrUnknown(data['lead_days']!, _leadDaysMeta),
      );
    }
    if (data.containsKey('baseline_on')) {
      context.handle(
        _baselineOnMeta,
        baselineOn.isAcceptableOrUnknown(data['baseline_on']!, _baselineOnMeta),
      );
    }
    if (data.containsKey('baseline_total_m')) {
      context.handle(
        _baselineTotalMMeta,
        baselineTotalM.isAcceptableOrUnknown(
          data['baseline_total_m']!,
          _baselineTotalMMeta,
        ),
      );
    }
    if (data.containsKey('source_kind')) {
      context.handle(
        _sourceKindMeta,
        sourceKind.isAcceptableOrUnknown(data['source_kind']!, _sourceKindMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceKindMeta);
    }
    if (data.containsKey('source_ref')) {
      context.handle(
        _sourceRefMeta,
        sourceRef.isAcceptableOrUnknown(data['source_ref']!, _sourceRefMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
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
    if (data.containsKey('hlc')) {
      context.handle(
        _hlcMeta,
        hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta),
      );
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MaintenancePlan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MaintenancePlan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      procedureId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}procedure_id'],
      )!,
      intervalM: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_m'],
      ),
      intervalTimeN: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_time_n'],
      ),
      intervalTimeUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}interval_time_unit'],
      ),
      combine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}combine'],
      )!,
      leadM: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lead_m'],
      )!,
      leadDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lead_days'],
      )!,
      baselineOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}baseline_on'],
      ),
      baselineTotalM: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}baseline_total_m'],
      ),
      sourceKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_kind'],
      )!,
      sourceRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_ref'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      hlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hlc'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
    );
  }

  @override
  MaintenancePlans createAlias(String alias) {
    return MaintenancePlans(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'CHECK (interval_m IS NOT NULL OR interval_time_n IS NOT NULL)',
    'CHECK ((interval_time_n IS NULL) = (interval_time_unit IS NULL))',
    'CHECK (source_kind = \'user\' OR source_ref IS NOT NULL)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class MaintenancePlan extends DataClass implements Insertable<MaintenancePlan> {
  final String id;
  final String vehicleId;
  final String procedureId;
  final int? intervalM;
  final int? intervalTimeN;
  final String? intervalTimeUnit;
  final String combine;
  final int leadM;
  final int leadDays;
  final String? baselineOn;

  /// si se hizo antes de usar la app
  final int? baselineTotalM;
  final String sourceKind;
  final String? sourceRef;
  final int isActive;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String hlc;
  final String deviceId;
  const MaintenancePlan({
    required this.id,
    required this.vehicleId,
    required this.procedureId,
    this.intervalM,
    this.intervalTimeN,
    this.intervalTimeUnit,
    required this.combine,
    required this.leadM,
    required this.leadDays,
    this.baselineOn,
    this.baselineTotalM,
    required this.sourceKind,
    this.sourceRef,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.hlc,
    required this.deviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['procedure_id'] = Variable<String>(procedureId);
    if (!nullToAbsent || intervalM != null) {
      map['interval_m'] = Variable<int>(intervalM);
    }
    if (!nullToAbsent || intervalTimeN != null) {
      map['interval_time_n'] = Variable<int>(intervalTimeN);
    }
    if (!nullToAbsent || intervalTimeUnit != null) {
      map['interval_time_unit'] = Variable<String>(intervalTimeUnit);
    }
    map['combine'] = Variable<String>(combine);
    map['lead_m'] = Variable<int>(leadM);
    map['lead_days'] = Variable<int>(leadDays);
    if (!nullToAbsent || baselineOn != null) {
      map['baseline_on'] = Variable<String>(baselineOn);
    }
    if (!nullToAbsent || baselineTotalM != null) {
      map['baseline_total_m'] = Variable<int>(baselineTotalM);
    }
    map['source_kind'] = Variable<String>(sourceKind);
    if (!nullToAbsent || sourceRef != null) {
      map['source_ref'] = Variable<String>(sourceRef);
    }
    map['is_active'] = Variable<int>(isActive);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['hlc'] = Variable<String>(hlc);
    map['device_id'] = Variable<String>(deviceId);
    return map;
  }

  MaintenancePlansCompanion toCompanion(bool nullToAbsent) {
    return MaintenancePlansCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      procedureId: Value(procedureId),
      intervalM: intervalM == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalM),
      intervalTimeN: intervalTimeN == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalTimeN),
      intervalTimeUnit: intervalTimeUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalTimeUnit),
      combine: Value(combine),
      leadM: Value(leadM),
      leadDays: Value(leadDays),
      baselineOn: baselineOn == null && nullToAbsent
          ? const Value.absent()
          : Value(baselineOn),
      baselineTotalM: baselineTotalM == null && nullToAbsent
          ? const Value.absent()
          : Value(baselineTotalM),
      sourceKind: Value(sourceKind),
      sourceRef: sourceRef == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceRef),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      hlc: Value(hlc),
      deviceId: Value(deviceId),
    );
  }

  factory MaintenancePlan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MaintenancePlan(
      id: serializer.fromJson<String>(json['id']),
      vehicleId: serializer.fromJson<String>(json['vehicle_id']),
      procedureId: serializer.fromJson<String>(json['procedure_id']),
      intervalM: serializer.fromJson<int?>(json['interval_m']),
      intervalTimeN: serializer.fromJson<int?>(json['interval_time_n']),
      intervalTimeUnit: serializer.fromJson<String?>(
        json['interval_time_unit'],
      ),
      combine: serializer.fromJson<String>(json['combine']),
      leadM: serializer.fromJson<int>(json['lead_m']),
      leadDays: serializer.fromJson<int>(json['lead_days']),
      baselineOn: serializer.fromJson<String?>(json['baseline_on']),
      baselineTotalM: serializer.fromJson<int?>(json['baseline_total_m']),
      sourceKind: serializer.fromJson<String>(json['source_kind']),
      sourceRef: serializer.fromJson<String?>(json['source_ref']),
      isActive: serializer.fromJson<int>(json['is_active']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      deletedAt: serializer.fromJson<int?>(json['deleted_at']),
      hlc: serializer.fromJson<String>(json['hlc']),
      deviceId: serializer.fromJson<String>(json['device_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vehicle_id': serializer.toJson<String>(vehicleId),
      'procedure_id': serializer.toJson<String>(procedureId),
      'interval_m': serializer.toJson<int?>(intervalM),
      'interval_time_n': serializer.toJson<int?>(intervalTimeN),
      'interval_time_unit': serializer.toJson<String?>(intervalTimeUnit),
      'combine': serializer.toJson<String>(combine),
      'lead_m': serializer.toJson<int>(leadM),
      'lead_days': serializer.toJson<int>(leadDays),
      'baseline_on': serializer.toJson<String?>(baselineOn),
      'baseline_total_m': serializer.toJson<int?>(baselineTotalM),
      'source_kind': serializer.toJson<String>(sourceKind),
      'source_ref': serializer.toJson<String?>(sourceRef),
      'is_active': serializer.toJson<int>(isActive),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'deleted_at': serializer.toJson<int?>(deletedAt),
      'hlc': serializer.toJson<String>(hlc),
      'device_id': serializer.toJson<String>(deviceId),
    };
  }

  MaintenancePlan copyWith({
    String? id,
    String? vehicleId,
    String? procedureId,
    Value<int?> intervalM = const Value.absent(),
    Value<int?> intervalTimeN = const Value.absent(),
    Value<String?> intervalTimeUnit = const Value.absent(),
    String? combine,
    int? leadM,
    int? leadDays,
    Value<String?> baselineOn = const Value.absent(),
    Value<int?> baselineTotalM = const Value.absent(),
    String? sourceKind,
    Value<String?> sourceRef = const Value.absent(),
    int? isActive,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? hlc,
    String? deviceId,
  }) => MaintenancePlan(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    procedureId: procedureId ?? this.procedureId,
    intervalM: intervalM.present ? intervalM.value : this.intervalM,
    intervalTimeN: intervalTimeN.present
        ? intervalTimeN.value
        : this.intervalTimeN,
    intervalTimeUnit: intervalTimeUnit.present
        ? intervalTimeUnit.value
        : this.intervalTimeUnit,
    combine: combine ?? this.combine,
    leadM: leadM ?? this.leadM,
    leadDays: leadDays ?? this.leadDays,
    baselineOn: baselineOn.present ? baselineOn.value : this.baselineOn,
    baselineTotalM: baselineTotalM.present
        ? baselineTotalM.value
        : this.baselineTotalM,
    sourceKind: sourceKind ?? this.sourceKind,
    sourceRef: sourceRef.present ? sourceRef.value : this.sourceRef,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    hlc: hlc ?? this.hlc,
    deviceId: deviceId ?? this.deviceId,
  );
  MaintenancePlan copyWithCompanion(MaintenancePlansCompanion data) {
    return MaintenancePlan(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      procedureId: data.procedureId.present
          ? data.procedureId.value
          : this.procedureId,
      intervalM: data.intervalM.present ? data.intervalM.value : this.intervalM,
      intervalTimeN: data.intervalTimeN.present
          ? data.intervalTimeN.value
          : this.intervalTimeN,
      intervalTimeUnit: data.intervalTimeUnit.present
          ? data.intervalTimeUnit.value
          : this.intervalTimeUnit,
      combine: data.combine.present ? data.combine.value : this.combine,
      leadM: data.leadM.present ? data.leadM.value : this.leadM,
      leadDays: data.leadDays.present ? data.leadDays.value : this.leadDays,
      baselineOn: data.baselineOn.present
          ? data.baselineOn.value
          : this.baselineOn,
      baselineTotalM: data.baselineTotalM.present
          ? data.baselineTotalM.value
          : this.baselineTotalM,
      sourceKind: data.sourceKind.present
          ? data.sourceKind.value
          : this.sourceKind,
      sourceRef: data.sourceRef.present ? data.sourceRef.value : this.sourceRef,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MaintenancePlan(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('procedureId: $procedureId, ')
          ..write('intervalM: $intervalM, ')
          ..write('intervalTimeN: $intervalTimeN, ')
          ..write('intervalTimeUnit: $intervalTimeUnit, ')
          ..write('combine: $combine, ')
          ..write('leadM: $leadM, ')
          ..write('leadDays: $leadDays, ')
          ..write('baselineOn: $baselineOn, ')
          ..write('baselineTotalM: $baselineTotalM, ')
          ..write('sourceKind: $sourceKind, ')
          ..write('sourceRef: $sourceRef, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    procedureId,
    intervalM,
    intervalTimeN,
    intervalTimeUnit,
    combine,
    leadM,
    leadDays,
    baselineOn,
    baselineTotalM,
    sourceKind,
    sourceRef,
    isActive,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MaintenancePlan &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.procedureId == this.procedureId &&
          other.intervalM == this.intervalM &&
          other.intervalTimeN == this.intervalTimeN &&
          other.intervalTimeUnit == this.intervalTimeUnit &&
          other.combine == this.combine &&
          other.leadM == this.leadM &&
          other.leadDays == this.leadDays &&
          other.baselineOn == this.baselineOn &&
          other.baselineTotalM == this.baselineTotalM &&
          other.sourceKind == this.sourceKind &&
          other.sourceRef == this.sourceRef &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.hlc == this.hlc &&
          other.deviceId == this.deviceId);
}

class MaintenancePlansCompanion extends UpdateCompanion<MaintenancePlan> {
  final Value<String> id;
  final Value<String> vehicleId;
  final Value<String> procedureId;
  final Value<int?> intervalM;
  final Value<int?> intervalTimeN;
  final Value<String?> intervalTimeUnit;
  final Value<String> combine;
  final Value<int> leadM;
  final Value<int> leadDays;
  final Value<String?> baselineOn;
  final Value<int?> baselineTotalM;
  final Value<String> sourceKind;
  final Value<String?> sourceRef;
  final Value<int> isActive;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> hlc;
  final Value<String> deviceId;
  final Value<int> rowid;
  const MaintenancePlansCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.procedureId = const Value.absent(),
    this.intervalM = const Value.absent(),
    this.intervalTimeN = const Value.absent(),
    this.intervalTimeUnit = const Value.absent(),
    this.combine = const Value.absent(),
    this.leadM = const Value.absent(),
    this.leadDays = const Value.absent(),
    this.baselineOn = const Value.absent(),
    this.baselineTotalM = const Value.absent(),
    this.sourceKind = const Value.absent(),
    this.sourceRef = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.hlc = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MaintenancePlansCompanion.insert({
    required String id,
    required String vehicleId,
    required String procedureId,
    this.intervalM = const Value.absent(),
    this.intervalTimeN = const Value.absent(),
    this.intervalTimeUnit = const Value.absent(),
    this.combine = const Value.absent(),
    this.leadM = const Value.absent(),
    this.leadDays = const Value.absent(),
    this.baselineOn = const Value.absent(),
    this.baselineTotalM = const Value.absent(),
    required String sourceKind,
    this.sourceRef = const Value.absent(),
    this.isActive = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String hlc,
    required String deviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       vehicleId = Value(vehicleId),
       procedureId = Value(procedureId),
       sourceKind = Value(sourceKind),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       hlc = Value(hlc),
       deviceId = Value(deviceId);
  static Insertable<MaintenancePlan> custom({
    Expression<String>? id,
    Expression<String>? vehicleId,
    Expression<String>? procedureId,
    Expression<int>? intervalM,
    Expression<int>? intervalTimeN,
    Expression<String>? intervalTimeUnit,
    Expression<String>? combine,
    Expression<int>? leadM,
    Expression<int>? leadDays,
    Expression<String>? baselineOn,
    Expression<int>? baselineTotalM,
    Expression<String>? sourceKind,
    Expression<String>? sourceRef,
    Expression<int>? isActive,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? hlc,
    Expression<String>? deviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (procedureId != null) 'procedure_id': procedureId,
      if (intervalM != null) 'interval_m': intervalM,
      if (intervalTimeN != null) 'interval_time_n': intervalTimeN,
      if (intervalTimeUnit != null) 'interval_time_unit': intervalTimeUnit,
      if (combine != null) 'combine': combine,
      if (leadM != null) 'lead_m': leadM,
      if (leadDays != null) 'lead_days': leadDays,
      if (baselineOn != null) 'baseline_on': baselineOn,
      if (baselineTotalM != null) 'baseline_total_m': baselineTotalM,
      if (sourceKind != null) 'source_kind': sourceKind,
      if (sourceRef != null) 'source_ref': sourceRef,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (hlc != null) 'hlc': hlc,
      if (deviceId != null) 'device_id': deviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MaintenancePlansCompanion copyWith({
    Value<String>? id,
    Value<String>? vehicleId,
    Value<String>? procedureId,
    Value<int?>? intervalM,
    Value<int?>? intervalTimeN,
    Value<String?>? intervalTimeUnit,
    Value<String>? combine,
    Value<int>? leadM,
    Value<int>? leadDays,
    Value<String?>? baselineOn,
    Value<int?>? baselineTotalM,
    Value<String>? sourceKind,
    Value<String?>? sourceRef,
    Value<int>? isActive,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? hlc,
    Value<String>? deviceId,
    Value<int>? rowid,
  }) {
    return MaintenancePlansCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      procedureId: procedureId ?? this.procedureId,
      intervalM: intervalM ?? this.intervalM,
      intervalTimeN: intervalTimeN ?? this.intervalTimeN,
      intervalTimeUnit: intervalTimeUnit ?? this.intervalTimeUnit,
      combine: combine ?? this.combine,
      leadM: leadM ?? this.leadM,
      leadDays: leadDays ?? this.leadDays,
      baselineOn: baselineOn ?? this.baselineOn,
      baselineTotalM: baselineTotalM ?? this.baselineTotalM,
      sourceKind: sourceKind ?? this.sourceKind,
      sourceRef: sourceRef ?? this.sourceRef,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      hlc: hlc ?? this.hlc,
      deviceId: deviceId ?? this.deviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (procedureId.present) {
      map['procedure_id'] = Variable<String>(procedureId.value);
    }
    if (intervalM.present) {
      map['interval_m'] = Variable<int>(intervalM.value);
    }
    if (intervalTimeN.present) {
      map['interval_time_n'] = Variable<int>(intervalTimeN.value);
    }
    if (intervalTimeUnit.present) {
      map['interval_time_unit'] = Variable<String>(intervalTimeUnit.value);
    }
    if (combine.present) {
      map['combine'] = Variable<String>(combine.value);
    }
    if (leadM.present) {
      map['lead_m'] = Variable<int>(leadM.value);
    }
    if (leadDays.present) {
      map['lead_days'] = Variable<int>(leadDays.value);
    }
    if (baselineOn.present) {
      map['baseline_on'] = Variable<String>(baselineOn.value);
    }
    if (baselineTotalM.present) {
      map['baseline_total_m'] = Variable<int>(baselineTotalM.value);
    }
    if (sourceKind.present) {
      map['source_kind'] = Variable<String>(sourceKind.value);
    }
    if (sourceRef.present) {
      map['source_ref'] = Variable<String>(sourceRef.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<int>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MaintenancePlansCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('procedureId: $procedureId, ')
          ..write('intervalM: $intervalM, ')
          ..write('intervalTimeN: $intervalTimeN, ')
          ..write('intervalTimeUnit: $intervalTimeUnit, ')
          ..write('combine: $combine, ')
          ..write('leadM: $leadM, ')
          ..write('leadDays: $leadDays, ')
          ..write('baselineOn: $baselineOn, ')
          ..write('baselineTotalM: $baselineTotalM, ')
          ..write('sourceKind: $sourceKind, ')
          ..write('sourceRef: $sourceRef, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class FuelFills extends Table with TableInfo<FuelFills, FuelFill> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  FuelFills(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY REFERENCES entries(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _fillKindMeta = const VerificationMeta(
    'fillKind',
  );
  late final GeneratedColumn<String> fillKind = GeneratedColumn<String>(
    'fill_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (fill_kind IN (\'full\', \'partial\'))',
  );
  static const VerificationMeta _volumeMlMeta = const VerificationMeta(
    'volumeMl',
  );
  late final GeneratedColumn<int> volumeMl = GeneratedColumn<int>(
    'volume_ml',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (volume_ml > 0)',
  );
  static const VerificationMeta _unitPriceMinorMeta = const VerificationMeta(
    'unitPriceMinor',
  );
  late final GeneratedColumn<int> unitPriceMinor = GeneratedColumn<int>(
    'unit_price_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (unit_price_minor > 0)',
  );
  static const VerificationMeta _enteredUnitMeta = const VerificationMeta(
    'enteredUnit',
  );
  late final GeneratedColumn<String> enteredUnit = GeneratedColumn<String>(
    'entered_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (entered_unit IN (\'gal_us\', \'l\'))',
  );
  static const VerificationMeta _derivedFieldMeta = const VerificationMeta(
    'derivedField',
  );
  late final GeneratedColumn<String> derivedField = GeneratedColumn<String>(
    'derived_field',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'CHECK (derived_field IN (\'volume\', \'unit_price\', \'total\'))',
  );
  static const VerificationMeta _missedBeforeMeta = const VerificationMeta(
    'missedBefore',
  );
  late final GeneratedColumn<int> missedBefore = GeneratedColumn<int>(
    'missed_before',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (missed_before IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _levelAfterPctMeta = const VerificationMeta(
    'levelAfterPct',
  );
  late final GeneratedColumn<int> levelAfterPct = GeneratedColumn<int>(
    'level_after_pct',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (level_after_pct BETWEEN 0 AND 100)',
  );
  static const VerificationMeta _fuelGradeMeta = const VerificationMeta(
    'fuelGrade',
  );
  late final GeneratedColumn<String> fuelGrade = GeneratedColumn<String>(
    'fuel_grade',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    entryId,
    fillKind,
    volumeMl,
    unitPriceMinor,
    enteredUnit,
    derivedField,
    missedBefore,
    levelAfterPct,
    fuelGrade,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fuel_fills';
  @override
  VerificationContext validateIntegrity(
    Insertable<FuelFill> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('fill_kind')) {
      context.handle(
        _fillKindMeta,
        fillKind.isAcceptableOrUnknown(data['fill_kind']!, _fillKindMeta),
      );
    } else if (isInserting) {
      context.missing(_fillKindMeta);
    }
    if (data.containsKey('volume_ml')) {
      context.handle(
        _volumeMlMeta,
        volumeMl.isAcceptableOrUnknown(data['volume_ml']!, _volumeMlMeta),
      );
    } else if (isInserting) {
      context.missing(_volumeMlMeta);
    }
    if (data.containsKey('unit_price_minor')) {
      context.handle(
        _unitPriceMinorMeta,
        unitPriceMinor.isAcceptableOrUnknown(
          data['unit_price_minor']!,
          _unitPriceMinorMeta,
        ),
      );
    }
    if (data.containsKey('entered_unit')) {
      context.handle(
        _enteredUnitMeta,
        enteredUnit.isAcceptableOrUnknown(
          data['entered_unit']!,
          _enteredUnitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_enteredUnitMeta);
    }
    if (data.containsKey('derived_field')) {
      context.handle(
        _derivedFieldMeta,
        derivedField.isAcceptableOrUnknown(
          data['derived_field']!,
          _derivedFieldMeta,
        ),
      );
    }
    if (data.containsKey('missed_before')) {
      context.handle(
        _missedBeforeMeta,
        missedBefore.isAcceptableOrUnknown(
          data['missed_before']!,
          _missedBeforeMeta,
        ),
      );
    }
    if (data.containsKey('level_after_pct')) {
      context.handle(
        _levelAfterPctMeta,
        levelAfterPct.isAcceptableOrUnknown(
          data['level_after_pct']!,
          _levelAfterPctMeta,
        ),
      );
    }
    if (data.containsKey('fuel_grade')) {
      context.handle(
        _fuelGradeMeta,
        fuelGrade.isAcceptableOrUnknown(data['fuel_grade']!, _fuelGradeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entryId};
  @override
  FuelFill map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FuelFill(
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      fillKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fill_kind'],
      )!,
      volumeMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}volume_ml'],
      )!,
      unitPriceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_price_minor'],
      ),
      enteredUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entered_unit'],
      )!,
      derivedField: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}derived_field'],
      ),
      missedBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}missed_before'],
      )!,
      levelAfterPct: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level_after_pct'],
      ),
      fuelGrade: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fuel_grade'],
      ),
    );
  }

  @override
  FuelFills createAlias(String alias) {
    return FuelFills(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class FuelFill extends DataClass implements Insertable<FuelFill> {
  final String entryId;
  final String fillKind;
  final int volumeMl;
  final int? unitPriceMinor;
  final String enteredUnit;
  final String? derivedField;

  /// cuál calculó la app
  final int missedBefore;

  /// olvidó registrar una anterior
  final int? levelAfterPct;
  final String? fuelGrade;
  const FuelFill({
    required this.entryId,
    required this.fillKind,
    required this.volumeMl,
    this.unitPriceMinor,
    required this.enteredUnit,
    this.derivedField,
    required this.missedBefore,
    this.levelAfterPct,
    this.fuelGrade,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entry_id'] = Variable<String>(entryId);
    map['fill_kind'] = Variable<String>(fillKind);
    map['volume_ml'] = Variable<int>(volumeMl);
    if (!nullToAbsent || unitPriceMinor != null) {
      map['unit_price_minor'] = Variable<int>(unitPriceMinor);
    }
    map['entered_unit'] = Variable<String>(enteredUnit);
    if (!nullToAbsent || derivedField != null) {
      map['derived_field'] = Variable<String>(derivedField);
    }
    map['missed_before'] = Variable<int>(missedBefore);
    if (!nullToAbsent || levelAfterPct != null) {
      map['level_after_pct'] = Variable<int>(levelAfterPct);
    }
    if (!nullToAbsent || fuelGrade != null) {
      map['fuel_grade'] = Variable<String>(fuelGrade);
    }
    return map;
  }

  FuelFillsCompanion toCompanion(bool nullToAbsent) {
    return FuelFillsCompanion(
      entryId: Value(entryId),
      fillKind: Value(fillKind),
      volumeMl: Value(volumeMl),
      unitPriceMinor: unitPriceMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(unitPriceMinor),
      enteredUnit: Value(enteredUnit),
      derivedField: derivedField == null && nullToAbsent
          ? const Value.absent()
          : Value(derivedField),
      missedBefore: Value(missedBefore),
      levelAfterPct: levelAfterPct == null && nullToAbsent
          ? const Value.absent()
          : Value(levelAfterPct),
      fuelGrade: fuelGrade == null && nullToAbsent
          ? const Value.absent()
          : Value(fuelGrade),
    );
  }

  factory FuelFill.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FuelFill(
      entryId: serializer.fromJson<String>(json['entry_id']),
      fillKind: serializer.fromJson<String>(json['fill_kind']),
      volumeMl: serializer.fromJson<int>(json['volume_ml']),
      unitPriceMinor: serializer.fromJson<int?>(json['unit_price_minor']),
      enteredUnit: serializer.fromJson<String>(json['entered_unit']),
      derivedField: serializer.fromJson<String?>(json['derived_field']),
      missedBefore: serializer.fromJson<int>(json['missed_before']),
      levelAfterPct: serializer.fromJson<int?>(json['level_after_pct']),
      fuelGrade: serializer.fromJson<String?>(json['fuel_grade']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entry_id': serializer.toJson<String>(entryId),
      'fill_kind': serializer.toJson<String>(fillKind),
      'volume_ml': serializer.toJson<int>(volumeMl),
      'unit_price_minor': serializer.toJson<int?>(unitPriceMinor),
      'entered_unit': serializer.toJson<String>(enteredUnit),
      'derived_field': serializer.toJson<String?>(derivedField),
      'missed_before': serializer.toJson<int>(missedBefore),
      'level_after_pct': serializer.toJson<int?>(levelAfterPct),
      'fuel_grade': serializer.toJson<String?>(fuelGrade),
    };
  }

  FuelFill copyWith({
    String? entryId,
    String? fillKind,
    int? volumeMl,
    Value<int?> unitPriceMinor = const Value.absent(),
    String? enteredUnit,
    Value<String?> derivedField = const Value.absent(),
    int? missedBefore,
    Value<int?> levelAfterPct = const Value.absent(),
    Value<String?> fuelGrade = const Value.absent(),
  }) => FuelFill(
    entryId: entryId ?? this.entryId,
    fillKind: fillKind ?? this.fillKind,
    volumeMl: volumeMl ?? this.volumeMl,
    unitPriceMinor: unitPriceMinor.present
        ? unitPriceMinor.value
        : this.unitPriceMinor,
    enteredUnit: enteredUnit ?? this.enteredUnit,
    derivedField: derivedField.present ? derivedField.value : this.derivedField,
    missedBefore: missedBefore ?? this.missedBefore,
    levelAfterPct: levelAfterPct.present
        ? levelAfterPct.value
        : this.levelAfterPct,
    fuelGrade: fuelGrade.present ? fuelGrade.value : this.fuelGrade,
  );
  FuelFill copyWithCompanion(FuelFillsCompanion data) {
    return FuelFill(
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      fillKind: data.fillKind.present ? data.fillKind.value : this.fillKind,
      volumeMl: data.volumeMl.present ? data.volumeMl.value : this.volumeMl,
      unitPriceMinor: data.unitPriceMinor.present
          ? data.unitPriceMinor.value
          : this.unitPriceMinor,
      enteredUnit: data.enteredUnit.present
          ? data.enteredUnit.value
          : this.enteredUnit,
      derivedField: data.derivedField.present
          ? data.derivedField.value
          : this.derivedField,
      missedBefore: data.missedBefore.present
          ? data.missedBefore.value
          : this.missedBefore,
      levelAfterPct: data.levelAfterPct.present
          ? data.levelAfterPct.value
          : this.levelAfterPct,
      fuelGrade: data.fuelGrade.present ? data.fuelGrade.value : this.fuelGrade,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FuelFill(')
          ..write('entryId: $entryId, ')
          ..write('fillKind: $fillKind, ')
          ..write('volumeMl: $volumeMl, ')
          ..write('unitPriceMinor: $unitPriceMinor, ')
          ..write('enteredUnit: $enteredUnit, ')
          ..write('derivedField: $derivedField, ')
          ..write('missedBefore: $missedBefore, ')
          ..write('levelAfterPct: $levelAfterPct, ')
          ..write('fuelGrade: $fuelGrade')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    entryId,
    fillKind,
    volumeMl,
    unitPriceMinor,
    enteredUnit,
    derivedField,
    missedBefore,
    levelAfterPct,
    fuelGrade,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FuelFill &&
          other.entryId == this.entryId &&
          other.fillKind == this.fillKind &&
          other.volumeMl == this.volumeMl &&
          other.unitPriceMinor == this.unitPriceMinor &&
          other.enteredUnit == this.enteredUnit &&
          other.derivedField == this.derivedField &&
          other.missedBefore == this.missedBefore &&
          other.levelAfterPct == this.levelAfterPct &&
          other.fuelGrade == this.fuelGrade);
}

class FuelFillsCompanion extends UpdateCompanion<FuelFill> {
  final Value<String> entryId;
  final Value<String> fillKind;
  final Value<int> volumeMl;
  final Value<int?> unitPriceMinor;
  final Value<String> enteredUnit;
  final Value<String?> derivedField;
  final Value<int> missedBefore;
  final Value<int?> levelAfterPct;
  final Value<String?> fuelGrade;
  final Value<int> rowid;
  const FuelFillsCompanion({
    this.entryId = const Value.absent(),
    this.fillKind = const Value.absent(),
    this.volumeMl = const Value.absent(),
    this.unitPriceMinor = const Value.absent(),
    this.enteredUnit = const Value.absent(),
    this.derivedField = const Value.absent(),
    this.missedBefore = const Value.absent(),
    this.levelAfterPct = const Value.absent(),
    this.fuelGrade = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FuelFillsCompanion.insert({
    required String entryId,
    required String fillKind,
    required int volumeMl,
    this.unitPriceMinor = const Value.absent(),
    required String enteredUnit,
    this.derivedField = const Value.absent(),
    this.missedBefore = const Value.absent(),
    this.levelAfterPct = const Value.absent(),
    this.fuelGrade = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : entryId = Value(entryId),
       fillKind = Value(fillKind),
       volumeMl = Value(volumeMl),
       enteredUnit = Value(enteredUnit);
  static Insertable<FuelFill> custom({
    Expression<String>? entryId,
    Expression<String>? fillKind,
    Expression<int>? volumeMl,
    Expression<int>? unitPriceMinor,
    Expression<String>? enteredUnit,
    Expression<String>? derivedField,
    Expression<int>? missedBefore,
    Expression<int>? levelAfterPct,
    Expression<String>? fuelGrade,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entryId != null) 'entry_id': entryId,
      if (fillKind != null) 'fill_kind': fillKind,
      if (volumeMl != null) 'volume_ml': volumeMl,
      if (unitPriceMinor != null) 'unit_price_minor': unitPriceMinor,
      if (enteredUnit != null) 'entered_unit': enteredUnit,
      if (derivedField != null) 'derived_field': derivedField,
      if (missedBefore != null) 'missed_before': missedBefore,
      if (levelAfterPct != null) 'level_after_pct': levelAfterPct,
      if (fuelGrade != null) 'fuel_grade': fuelGrade,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FuelFillsCompanion copyWith({
    Value<String>? entryId,
    Value<String>? fillKind,
    Value<int>? volumeMl,
    Value<int?>? unitPriceMinor,
    Value<String>? enteredUnit,
    Value<String?>? derivedField,
    Value<int>? missedBefore,
    Value<int?>? levelAfterPct,
    Value<String?>? fuelGrade,
    Value<int>? rowid,
  }) {
    return FuelFillsCompanion(
      entryId: entryId ?? this.entryId,
      fillKind: fillKind ?? this.fillKind,
      volumeMl: volumeMl ?? this.volumeMl,
      unitPriceMinor: unitPriceMinor ?? this.unitPriceMinor,
      enteredUnit: enteredUnit ?? this.enteredUnit,
      derivedField: derivedField ?? this.derivedField,
      missedBefore: missedBefore ?? this.missedBefore,
      levelAfterPct: levelAfterPct ?? this.levelAfterPct,
      fuelGrade: fuelGrade ?? this.fuelGrade,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (fillKind.present) {
      map['fill_kind'] = Variable<String>(fillKind.value);
    }
    if (volumeMl.present) {
      map['volume_ml'] = Variable<int>(volumeMl.value);
    }
    if (unitPriceMinor.present) {
      map['unit_price_minor'] = Variable<int>(unitPriceMinor.value);
    }
    if (enteredUnit.present) {
      map['entered_unit'] = Variable<String>(enteredUnit.value);
    }
    if (derivedField.present) {
      map['derived_field'] = Variable<String>(derivedField.value);
    }
    if (missedBefore.present) {
      map['missed_before'] = Variable<int>(missedBefore.value);
    }
    if (levelAfterPct.present) {
      map['level_after_pct'] = Variable<int>(levelAfterPct.value);
    }
    if (fuelGrade.present) {
      map['fuel_grade'] = Variable<String>(fuelGrade.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FuelFillsCompanion(')
          ..write('entryId: $entryId, ')
          ..write('fillKind: $fillKind, ')
          ..write('volumeMl: $volumeMl, ')
          ..write('unitPriceMinor: $unitPriceMinor, ')
          ..write('enteredUnit: $enteredUnit, ')
          ..write('derivedField: $derivedField, ')
          ..write('missedBefore: $missedBefore, ')
          ..write('levelAfterPct: $levelAfterPct, ')
          ..write('fuelGrade: $fuelGrade, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class MaintenanceDetails extends Table
    with TableInfo<MaintenanceDetails, MaintenanceDetail> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  MaintenanceDetails(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY REFERENCES entries(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (kind IN (\'preventive\', \'corrective\', \'general_check\'))',
  );
  static const VerificationMeta _mechanicMeta = const VerificationMeta(
    'mechanic',
  );
  late final GeneratedColumn<String> mechanic = GeneratedColumn<String>(
    'mechanic',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [entryId, kind, mechanic, description];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'maintenance_details';
  @override
  VerificationContext validateIntegrity(
    Insertable<MaintenanceDetail> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('mechanic')) {
      context.handle(
        _mechanicMeta,
        mechanic.isAcceptableOrUnknown(data['mechanic']!, _mechanicMeta),
      );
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entryId};
  @override
  MaintenanceDetail map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MaintenanceDetail(
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      mechanic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mechanic'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
    );
  }

  @override
  MaintenanceDetails createAlias(String alias) {
    return MaintenanceDetails(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class MaintenanceDetail extends DataClass
    implements Insertable<MaintenanceDetail> {
  final String entryId;
  final String kind;
  final String? mechanic;

  /// SENSIBLE
  final String? description;
  const MaintenanceDetail({
    required this.entryId,
    required this.kind,
    this.mechanic,
    this.description,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entry_id'] = Variable<String>(entryId);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || mechanic != null) {
      map['mechanic'] = Variable<String>(mechanic);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    return map;
  }

  MaintenanceDetailsCompanion toCompanion(bool nullToAbsent) {
    return MaintenanceDetailsCompanion(
      entryId: Value(entryId),
      kind: Value(kind),
      mechanic: mechanic == null && nullToAbsent
          ? const Value.absent()
          : Value(mechanic),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
    );
  }

  factory MaintenanceDetail.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MaintenanceDetail(
      entryId: serializer.fromJson<String>(json['entry_id']),
      kind: serializer.fromJson<String>(json['kind']),
      mechanic: serializer.fromJson<String?>(json['mechanic']),
      description: serializer.fromJson<String?>(json['description']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entry_id': serializer.toJson<String>(entryId),
      'kind': serializer.toJson<String>(kind),
      'mechanic': serializer.toJson<String?>(mechanic),
      'description': serializer.toJson<String?>(description),
    };
  }

  MaintenanceDetail copyWith({
    String? entryId,
    String? kind,
    Value<String?> mechanic = const Value.absent(),
    Value<String?> description = const Value.absent(),
  }) => MaintenanceDetail(
    entryId: entryId ?? this.entryId,
    kind: kind ?? this.kind,
    mechanic: mechanic.present ? mechanic.value : this.mechanic,
    description: description.present ? description.value : this.description,
  );
  MaintenanceDetail copyWithCompanion(MaintenanceDetailsCompanion data) {
    return MaintenanceDetail(
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      kind: data.kind.present ? data.kind.value : this.kind,
      mechanic: data.mechanic.present ? data.mechanic.value : this.mechanic,
      description: data.description.present
          ? data.description.value
          : this.description,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceDetail(')
          ..write('entryId: $entryId, ')
          ..write('kind: $kind, ')
          ..write('mechanic: $mechanic, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(entryId, kind, mechanic, description);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MaintenanceDetail &&
          other.entryId == this.entryId &&
          other.kind == this.kind &&
          other.mechanic == this.mechanic &&
          other.description == this.description);
}

class MaintenanceDetailsCompanion extends UpdateCompanion<MaintenanceDetail> {
  final Value<String> entryId;
  final Value<String> kind;
  final Value<String?> mechanic;
  final Value<String?> description;
  final Value<int> rowid;
  const MaintenanceDetailsCompanion({
    this.entryId = const Value.absent(),
    this.kind = const Value.absent(),
    this.mechanic = const Value.absent(),
    this.description = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MaintenanceDetailsCompanion.insert({
    required String entryId,
    required String kind,
    this.mechanic = const Value.absent(),
    this.description = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : entryId = Value(entryId),
       kind = Value(kind);
  static Insertable<MaintenanceDetail> custom({
    Expression<String>? entryId,
    Expression<String>? kind,
    Expression<String>? mechanic,
    Expression<String>? description,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entryId != null) 'entry_id': entryId,
      if (kind != null) 'kind': kind,
      if (mechanic != null) 'mechanic': mechanic,
      if (description != null) 'description': description,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MaintenanceDetailsCompanion copyWith({
    Value<String>? entryId,
    Value<String>? kind,
    Value<String?>? mechanic,
    Value<String?>? description,
    Value<int>? rowid,
  }) {
    return MaintenanceDetailsCompanion(
      entryId: entryId ?? this.entryId,
      kind: kind ?? this.kind,
      mechanic: mechanic ?? this.mechanic,
      description: description ?? this.description,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (mechanic.present) {
      map['mechanic'] = Variable<String>(mechanic.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceDetailsCompanion(')
          ..write('entryId: $entryId, ')
          ..write('kind: $kind, ')
          ..write('mechanic: $mechanic, ')
          ..write('description: $description, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class AdditiveDetails extends Table
    with TableInfo<AdditiveDetails, AdditiveDetail> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AdditiveDetails(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY REFERENCES entries(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _productMeta = const VerificationMeta(
    'product',
  );
  late final GeneratedColumn<String> product = GeneratedColumn<String>(
    'product',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _appliedToMeta = const VerificationMeta(
    'appliedTo',
  );
  late final GeneratedColumn<String> appliedTo = GeneratedColumn<String>(
    'applied_to',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (applied_to IN (\'fuel\', \'oil\', \'coolant\', \'other\'))',
  );
  static const VerificationMeta _quantityMlMeta = const VerificationMeta(
    'quantityMl',
  );
  late final GeneratedColumn<int> quantityMl = GeneratedColumn<int>(
    'quantity_ml',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (quantity_ml > 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    entryId,
    product,
    appliedTo,
    quantityMl,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'additive_details';
  @override
  VerificationContext validateIntegrity(
    Insertable<AdditiveDetail> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('product')) {
      context.handle(
        _productMeta,
        product.isAcceptableOrUnknown(data['product']!, _productMeta),
      );
    } else if (isInserting) {
      context.missing(_productMeta);
    }
    if (data.containsKey('applied_to')) {
      context.handle(
        _appliedToMeta,
        appliedTo.isAcceptableOrUnknown(data['applied_to']!, _appliedToMeta),
      );
    } else if (isInserting) {
      context.missing(_appliedToMeta);
    }
    if (data.containsKey('quantity_ml')) {
      context.handle(
        _quantityMlMeta,
        quantityMl.isAcceptableOrUnknown(data['quantity_ml']!, _quantityMlMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entryId};
  @override
  AdditiveDetail map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AdditiveDetail(
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      product: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product'],
      )!,
      appliedTo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}applied_to'],
      )!,
      quantityMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity_ml'],
      ),
    );
  }

  @override
  AdditiveDetails createAlias(String alias) {
    return AdditiveDetails(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class AdditiveDetail extends DataClass implements Insertable<AdditiveDetail> {
  final String entryId;
  final String product;
  final String appliedTo;
  final int? quantityMl;
  const AdditiveDetail({
    required this.entryId,
    required this.product,
    required this.appliedTo,
    this.quantityMl,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entry_id'] = Variable<String>(entryId);
    map['product'] = Variable<String>(product);
    map['applied_to'] = Variable<String>(appliedTo);
    if (!nullToAbsent || quantityMl != null) {
      map['quantity_ml'] = Variable<int>(quantityMl);
    }
    return map;
  }

  AdditiveDetailsCompanion toCompanion(bool nullToAbsent) {
    return AdditiveDetailsCompanion(
      entryId: Value(entryId),
      product: Value(product),
      appliedTo: Value(appliedTo),
      quantityMl: quantityMl == null && nullToAbsent
          ? const Value.absent()
          : Value(quantityMl),
    );
  }

  factory AdditiveDetail.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AdditiveDetail(
      entryId: serializer.fromJson<String>(json['entry_id']),
      product: serializer.fromJson<String>(json['product']),
      appliedTo: serializer.fromJson<String>(json['applied_to']),
      quantityMl: serializer.fromJson<int?>(json['quantity_ml']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entry_id': serializer.toJson<String>(entryId),
      'product': serializer.toJson<String>(product),
      'applied_to': serializer.toJson<String>(appliedTo),
      'quantity_ml': serializer.toJson<int?>(quantityMl),
    };
  }

  AdditiveDetail copyWith({
    String? entryId,
    String? product,
    String? appliedTo,
    Value<int?> quantityMl = const Value.absent(),
  }) => AdditiveDetail(
    entryId: entryId ?? this.entryId,
    product: product ?? this.product,
    appliedTo: appliedTo ?? this.appliedTo,
    quantityMl: quantityMl.present ? quantityMl.value : this.quantityMl,
  );
  AdditiveDetail copyWithCompanion(AdditiveDetailsCompanion data) {
    return AdditiveDetail(
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      product: data.product.present ? data.product.value : this.product,
      appliedTo: data.appliedTo.present ? data.appliedTo.value : this.appliedTo,
      quantityMl: data.quantityMl.present
          ? data.quantityMl.value
          : this.quantityMl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AdditiveDetail(')
          ..write('entryId: $entryId, ')
          ..write('product: $product, ')
          ..write('appliedTo: $appliedTo, ')
          ..write('quantityMl: $quantityMl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(entryId, product, appliedTo, quantityMl);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AdditiveDetail &&
          other.entryId == this.entryId &&
          other.product == this.product &&
          other.appliedTo == this.appliedTo &&
          other.quantityMl == this.quantityMl);
}

class AdditiveDetailsCompanion extends UpdateCompanion<AdditiveDetail> {
  final Value<String> entryId;
  final Value<String> product;
  final Value<String> appliedTo;
  final Value<int?> quantityMl;
  final Value<int> rowid;
  const AdditiveDetailsCompanion({
    this.entryId = const Value.absent(),
    this.product = const Value.absent(),
    this.appliedTo = const Value.absent(),
    this.quantityMl = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AdditiveDetailsCompanion.insert({
    required String entryId,
    required String product,
    required String appliedTo,
    this.quantityMl = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : entryId = Value(entryId),
       product = Value(product),
       appliedTo = Value(appliedTo);
  static Insertable<AdditiveDetail> custom({
    Expression<String>? entryId,
    Expression<String>? product,
    Expression<String>? appliedTo,
    Expression<int>? quantityMl,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entryId != null) 'entry_id': entryId,
      if (product != null) 'product': product,
      if (appliedTo != null) 'applied_to': appliedTo,
      if (quantityMl != null) 'quantity_ml': quantityMl,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AdditiveDetailsCompanion copyWith({
    Value<String>? entryId,
    Value<String>? product,
    Value<String>? appliedTo,
    Value<int?>? quantityMl,
    Value<int>? rowid,
  }) {
    return AdditiveDetailsCompanion(
      entryId: entryId ?? this.entryId,
      product: product ?? this.product,
      appliedTo: appliedTo ?? this.appliedTo,
      quantityMl: quantityMl ?? this.quantityMl,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (product.present) {
      map['product'] = Variable<String>(product.value);
    }
    if (appliedTo.present) {
      map['applied_to'] = Variable<String>(appliedTo.value);
    }
    if (quantityMl.present) {
      map['quantity_ml'] = Variable<int>(quantityMl.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AdditiveDetailsCompanion(')
          ..write('entryId: $entryId, ')
          ..write('product: $product, ')
          ..write('appliedTo: $appliedTo, ')
          ..write('quantityMl: $quantityMl, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class WashDetails extends Table with TableInfo<WashDetails, WashDetail> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  WashDetails(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY REFERENCES entries(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _washTypeMeta = const VerificationMeta(
    'washType',
  );
  late final GeneratedColumn<String> washType = GeneratedColumn<String>(
    'wash_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [entryId, washType];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wash_details';
  @override
  VerificationContext validateIntegrity(
    Insertable<WashDetail> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('wash_type')) {
      context.handle(
        _washTypeMeta,
        washType.isAcceptableOrUnknown(data['wash_type']!, _washTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_washTypeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entryId};
  @override
  WashDetail map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WashDetail(
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      washType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wash_type'],
      )!,
    );
  }

  @override
  WashDetails createAlias(String alias) {
    return WashDetails(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class WashDetail extends DataClass implements Insertable<WashDetail> {
  final String entryId;
  final String washType;
  const WashDetail({required this.entryId, required this.washType});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entry_id'] = Variable<String>(entryId);
    map['wash_type'] = Variable<String>(washType);
    return map;
  }

  WashDetailsCompanion toCompanion(bool nullToAbsent) {
    return WashDetailsCompanion(
      entryId: Value(entryId),
      washType: Value(washType),
    );
  }

  factory WashDetail.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WashDetail(
      entryId: serializer.fromJson<String>(json['entry_id']),
      washType: serializer.fromJson<String>(json['wash_type']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entry_id': serializer.toJson<String>(entryId),
      'wash_type': serializer.toJson<String>(washType),
    };
  }

  WashDetail copyWith({String? entryId, String? washType}) => WashDetail(
    entryId: entryId ?? this.entryId,
    washType: washType ?? this.washType,
  );
  WashDetail copyWithCompanion(WashDetailsCompanion data) {
    return WashDetail(
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      washType: data.washType.present ? data.washType.value : this.washType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WashDetail(')
          ..write('entryId: $entryId, ')
          ..write('washType: $washType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(entryId, washType);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WashDetail &&
          other.entryId == this.entryId &&
          other.washType == this.washType);
}

class WashDetailsCompanion extends UpdateCompanion<WashDetail> {
  final Value<String> entryId;
  final Value<String> washType;
  final Value<int> rowid;
  const WashDetailsCompanion({
    this.entryId = const Value.absent(),
    this.washType = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WashDetailsCompanion.insert({
    required String entryId,
    required String washType,
    this.rowid = const Value.absent(),
  }) : entryId = Value(entryId),
       washType = Value(washType);
  static Insertable<WashDetail> custom({
    Expression<String>? entryId,
    Expression<String>? washType,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entryId != null) 'entry_id': entryId,
      if (washType != null) 'wash_type': washType,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WashDetailsCompanion copyWith({
    Value<String>? entryId,
    Value<String>? washType,
    Value<int>? rowid,
  }) {
    return WashDetailsCompanion(
      entryId: entryId ?? this.entryId,
      washType: washType ?? this.washType,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (washType.present) {
      map['wash_type'] = Variable<String>(washType.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WashDetailsCompanion(')
          ..write('entryId: $entryId, ')
          ..write('washType: $washType, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class IncidentDetails extends Table
    with TableInfo<IncidentDetails, IncidentDetail> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  IncidentDetails(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY REFERENCES entries(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _symptomMeta = const VerificationMeta(
    'symptom',
  );
  late final GeneratedColumn<String> symptom = GeneratedColumn<String>(
    'symptom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _componentKeyMeta = const VerificationMeta(
    'componentKey',
  );
  late final GeneratedColumn<String> componentKey = GeneratedColumn<String>(
    'component_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _severityMeta = const VerificationMeta(
    'severity',
  );
  late final GeneratedColumn<String> severity = GeneratedColumn<String>(
    'severity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (severity IN (\'minor\', \'moderate\', \'stops_bike\'))',
  );
  static const VerificationMeta _resolvedByEntryIdMeta = const VerificationMeta(
    'resolvedByEntryId',
  );
  late final GeneratedColumn<String> resolvedByEntryId =
      GeneratedColumn<String>(
        'resolved_by_entry_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: 'REFERENCES entries(id)',
      );
  @override
  List<GeneratedColumn> get $columns => [
    entryId,
    symptom,
    componentKey,
    severity,
    resolvedByEntryId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'incident_details';
  @override
  VerificationContext validateIntegrity(
    Insertable<IncidentDetail> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('symptom')) {
      context.handle(
        _symptomMeta,
        symptom.isAcceptableOrUnknown(data['symptom']!, _symptomMeta),
      );
    } else if (isInserting) {
      context.missing(_symptomMeta);
    }
    if (data.containsKey('component_key')) {
      context.handle(
        _componentKeyMeta,
        componentKey.isAcceptableOrUnknown(
          data['component_key']!,
          _componentKeyMeta,
        ),
      );
    }
    if (data.containsKey('severity')) {
      context.handle(
        _severityMeta,
        severity.isAcceptableOrUnknown(data['severity']!, _severityMeta),
      );
    } else if (isInserting) {
      context.missing(_severityMeta);
    }
    if (data.containsKey('resolved_by_entry_id')) {
      context.handle(
        _resolvedByEntryIdMeta,
        resolvedByEntryId.isAcceptableOrUnknown(
          data['resolved_by_entry_id']!,
          _resolvedByEntryIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entryId};
  @override
  IncidentDetail map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IncidentDetail(
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      symptom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symptom'],
      )!,
      componentKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}component_key'],
      ),
      severity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}severity'],
      )!,
      resolvedByEntryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resolved_by_entry_id'],
      ),
    );
  }

  @override
  IncidentDetails createAlias(String alias) {
    return IncidentDetails(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class IncidentDetail extends DataClass implements Insertable<IncidentDetail> {
  final String entryId;
  final String symptom;
  final String? componentKey;
  final String severity;
  final String? resolvedByEntryId;
  const IncidentDetail({
    required this.entryId,
    required this.symptom,
    this.componentKey,
    required this.severity,
    this.resolvedByEntryId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entry_id'] = Variable<String>(entryId);
    map['symptom'] = Variable<String>(symptom);
    if (!nullToAbsent || componentKey != null) {
      map['component_key'] = Variable<String>(componentKey);
    }
    map['severity'] = Variable<String>(severity);
    if (!nullToAbsent || resolvedByEntryId != null) {
      map['resolved_by_entry_id'] = Variable<String>(resolvedByEntryId);
    }
    return map;
  }

  IncidentDetailsCompanion toCompanion(bool nullToAbsent) {
    return IncidentDetailsCompanion(
      entryId: Value(entryId),
      symptom: Value(symptom),
      componentKey: componentKey == null && nullToAbsent
          ? const Value.absent()
          : Value(componentKey),
      severity: Value(severity),
      resolvedByEntryId: resolvedByEntryId == null && nullToAbsent
          ? const Value.absent()
          : Value(resolvedByEntryId),
    );
  }

  factory IncidentDetail.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IncidentDetail(
      entryId: serializer.fromJson<String>(json['entry_id']),
      symptom: serializer.fromJson<String>(json['symptom']),
      componentKey: serializer.fromJson<String?>(json['component_key']),
      severity: serializer.fromJson<String>(json['severity']),
      resolvedByEntryId: serializer.fromJson<String?>(
        json['resolved_by_entry_id'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entry_id': serializer.toJson<String>(entryId),
      'symptom': serializer.toJson<String>(symptom),
      'component_key': serializer.toJson<String?>(componentKey),
      'severity': serializer.toJson<String>(severity),
      'resolved_by_entry_id': serializer.toJson<String?>(resolvedByEntryId),
    };
  }

  IncidentDetail copyWith({
    String? entryId,
    String? symptom,
    Value<String?> componentKey = const Value.absent(),
    String? severity,
    Value<String?> resolvedByEntryId = const Value.absent(),
  }) => IncidentDetail(
    entryId: entryId ?? this.entryId,
    symptom: symptom ?? this.symptom,
    componentKey: componentKey.present ? componentKey.value : this.componentKey,
    severity: severity ?? this.severity,
    resolvedByEntryId: resolvedByEntryId.present
        ? resolvedByEntryId.value
        : this.resolvedByEntryId,
  );
  IncidentDetail copyWithCompanion(IncidentDetailsCompanion data) {
    return IncidentDetail(
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      symptom: data.symptom.present ? data.symptom.value : this.symptom,
      componentKey: data.componentKey.present
          ? data.componentKey.value
          : this.componentKey,
      severity: data.severity.present ? data.severity.value : this.severity,
      resolvedByEntryId: data.resolvedByEntryId.present
          ? data.resolvedByEntryId.value
          : this.resolvedByEntryId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IncidentDetail(')
          ..write('entryId: $entryId, ')
          ..write('symptom: $symptom, ')
          ..write('componentKey: $componentKey, ')
          ..write('severity: $severity, ')
          ..write('resolvedByEntryId: $resolvedByEntryId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(entryId, symptom, componentKey, severity, resolvedByEntryId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IncidentDetail &&
          other.entryId == this.entryId &&
          other.symptom == this.symptom &&
          other.componentKey == this.componentKey &&
          other.severity == this.severity &&
          other.resolvedByEntryId == this.resolvedByEntryId);
}

class IncidentDetailsCompanion extends UpdateCompanion<IncidentDetail> {
  final Value<String> entryId;
  final Value<String> symptom;
  final Value<String?> componentKey;
  final Value<String> severity;
  final Value<String?> resolvedByEntryId;
  final Value<int> rowid;
  const IncidentDetailsCompanion({
    this.entryId = const Value.absent(),
    this.symptom = const Value.absent(),
    this.componentKey = const Value.absent(),
    this.severity = const Value.absent(),
    this.resolvedByEntryId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IncidentDetailsCompanion.insert({
    required String entryId,
    required String symptom,
    this.componentKey = const Value.absent(),
    required String severity,
    this.resolvedByEntryId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : entryId = Value(entryId),
       symptom = Value(symptom),
       severity = Value(severity);
  static Insertable<IncidentDetail> custom({
    Expression<String>? entryId,
    Expression<String>? symptom,
    Expression<String>? componentKey,
    Expression<String>? severity,
    Expression<String>? resolvedByEntryId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entryId != null) 'entry_id': entryId,
      if (symptom != null) 'symptom': symptom,
      if (componentKey != null) 'component_key': componentKey,
      if (severity != null) 'severity': severity,
      if (resolvedByEntryId != null) 'resolved_by_entry_id': resolvedByEntryId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IncidentDetailsCompanion copyWith({
    Value<String>? entryId,
    Value<String>? symptom,
    Value<String?>? componentKey,
    Value<String>? severity,
    Value<String?>? resolvedByEntryId,
    Value<int>? rowid,
  }) {
    return IncidentDetailsCompanion(
      entryId: entryId ?? this.entryId,
      symptom: symptom ?? this.symptom,
      componentKey: componentKey ?? this.componentKey,
      severity: severity ?? this.severity,
      resolvedByEntryId: resolvedByEntryId ?? this.resolvedByEntryId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (symptom.present) {
      map['symptom'] = Variable<String>(symptom.value);
    }
    if (componentKey.present) {
      map['component_key'] = Variable<String>(componentKey.value);
    }
    if (severity.present) {
      map['severity'] = Variable<String>(severity.value);
    }
    if (resolvedByEntryId.present) {
      map['resolved_by_entry_id'] = Variable<String>(resolvedByEntryId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IncidentDetailsCompanion(')
          ..write('entryId: $entryId, ')
          ..write('symptom: $symptom, ')
          ..write('componentKey: $componentKey, ')
          ..write('severity: $severity, ')
          ..write('resolvedByEntryId: $resolvedByEntryId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class VehicleSpecs extends Table with TableInfo<VehicleSpecs, VehicleSpec> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  VehicleSpecs(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY',
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES vehicles(id)',
  );
  static const VerificationMeta _specKeyMeta = const VerificationMeta(
    'specKey',
  );
  late final GeneratedColumn<String> specKey = GeneratedColumn<String>(
    'spec_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _valueNumMeta = const VerificationMeta(
    'valueNum',
  );
  late final GeneratedColumn<double> valueNum = GeneratedColumn<double>(
    'value_num',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _valueTextMeta = const VerificationMeta(
    'valueText',
  );
  late final GeneratedColumn<String> valueText = GeneratedColumn<String>(
    'value_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _sourceKindMeta = const VerificationMeta(
    'sourceKind',
  );
  late final GeneratedColumn<String> sourceKind = GeneratedColumn<String>(
    'source_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (source_kind IN (\'manual\', \'plate\', \'measured\', \'user\', \'imported\'))',
  );
  static const VerificationMeta _sourceRefMeta = const VerificationMeta(
    'sourceRef',
  );
  late final GeneratedColumn<String> sourceRef = GeneratedColumn<String>(
    'source_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _validFromMeta = const VerificationMeta(
    'validFrom',
  );
  late final GeneratedColumn<String> validFrom = GeneratedColumn<String>(
    'valid_from',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (valid_from IS date(valid_from))',
  );
  static const VerificationMeta _validToMeta = const VerificationMeta(
    'validTo',
  );
  late final GeneratedColumn<String> validTo = GeneratedColumn<String>(
    'valid_to',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (valid_to IS date(valid_to))',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    specKey,
    valueNum,
    valueText,
    unit,
    sourceKind,
    sourceRef,
    validFrom,
    validTo,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vehicle_specs';
  @override
  VerificationContext validateIntegrity(
    Insertable<VehicleSpec> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('spec_key')) {
      context.handle(
        _specKeyMeta,
        specKey.isAcceptableOrUnknown(data['spec_key']!, _specKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_specKeyMeta);
    }
    if (data.containsKey('value_num')) {
      context.handle(
        _valueNumMeta,
        valueNum.isAcceptableOrUnknown(data['value_num']!, _valueNumMeta),
      );
    }
    if (data.containsKey('value_text')) {
      context.handle(
        _valueTextMeta,
        valueText.isAcceptableOrUnknown(data['value_text']!, _valueTextMeta),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('source_kind')) {
      context.handle(
        _sourceKindMeta,
        sourceKind.isAcceptableOrUnknown(data['source_kind']!, _sourceKindMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceKindMeta);
    }
    if (data.containsKey('source_ref')) {
      context.handle(
        _sourceRefMeta,
        sourceRef.isAcceptableOrUnknown(data['source_ref']!, _sourceRefMeta),
      );
    }
    if (data.containsKey('valid_from')) {
      context.handle(
        _validFromMeta,
        validFrom.isAcceptableOrUnknown(data['valid_from']!, _validFromMeta),
      );
    } else if (isInserting) {
      context.missing(_validFromMeta);
    }
    if (data.containsKey('valid_to')) {
      context.handle(
        _validToMeta,
        validTo.isAcceptableOrUnknown(data['valid_to']!, _validToMeta),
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
    if (data.containsKey('hlc')) {
      context.handle(
        _hlcMeta,
        hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta),
      );
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VehicleSpec map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VehicleSpec(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      specKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}spec_key'],
      )!,
      valueNum: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value_num'],
      ),
      valueText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value_text'],
      ),
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      ),
      sourceKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_kind'],
      )!,
      sourceRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_ref'],
      ),
      validFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valid_from'],
      )!,
      validTo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valid_to'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      hlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hlc'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
    );
  }

  @override
  VehicleSpecs createAlias(String alias) {
    return VehicleSpecs(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'CHECK (value_num IS NOT NULL OR value_text IS NOT NULL)',
    'CHECK (valid_to IS NULL OR valid_to >= valid_from)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class VehicleSpec extends DataClass implements Insertable<VehicleSpec> {
  final String id;
  final String vehicleId;
  final String specKey;

  /// 'fuel.tank_capacity_ml', 'tire.rear.size', 'custom.xxx'
  final double? valueNum;
  final String? valueText;
  final String? unit;
  final String sourceKind;
  final String? sourceRef;

  /// página del manual, enlace...
  final String validFrom;
  final String? validTo;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String hlc;
  final String deviceId;
  const VehicleSpec({
    required this.id,
    required this.vehicleId,
    required this.specKey,
    this.valueNum,
    this.valueText,
    this.unit,
    required this.sourceKind,
    this.sourceRef,
    required this.validFrom,
    this.validTo,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.hlc,
    required this.deviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['spec_key'] = Variable<String>(specKey);
    if (!nullToAbsent || valueNum != null) {
      map['value_num'] = Variable<double>(valueNum);
    }
    if (!nullToAbsent || valueText != null) {
      map['value_text'] = Variable<String>(valueText);
    }
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    map['source_kind'] = Variable<String>(sourceKind);
    if (!nullToAbsent || sourceRef != null) {
      map['source_ref'] = Variable<String>(sourceRef);
    }
    map['valid_from'] = Variable<String>(validFrom);
    if (!nullToAbsent || validTo != null) {
      map['valid_to'] = Variable<String>(validTo);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['hlc'] = Variable<String>(hlc);
    map['device_id'] = Variable<String>(deviceId);
    return map;
  }

  VehicleSpecsCompanion toCompanion(bool nullToAbsent) {
    return VehicleSpecsCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      specKey: Value(specKey),
      valueNum: valueNum == null && nullToAbsent
          ? const Value.absent()
          : Value(valueNum),
      valueText: valueText == null && nullToAbsent
          ? const Value.absent()
          : Value(valueText),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      sourceKind: Value(sourceKind),
      sourceRef: sourceRef == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceRef),
      validFrom: Value(validFrom),
      validTo: validTo == null && nullToAbsent
          ? const Value.absent()
          : Value(validTo),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      hlc: Value(hlc),
      deviceId: Value(deviceId),
    );
  }

  factory VehicleSpec.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VehicleSpec(
      id: serializer.fromJson<String>(json['id']),
      vehicleId: serializer.fromJson<String>(json['vehicle_id']),
      specKey: serializer.fromJson<String>(json['spec_key']),
      valueNum: serializer.fromJson<double?>(json['value_num']),
      valueText: serializer.fromJson<String?>(json['value_text']),
      unit: serializer.fromJson<String?>(json['unit']),
      sourceKind: serializer.fromJson<String>(json['source_kind']),
      sourceRef: serializer.fromJson<String?>(json['source_ref']),
      validFrom: serializer.fromJson<String>(json['valid_from']),
      validTo: serializer.fromJson<String?>(json['valid_to']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      deletedAt: serializer.fromJson<int?>(json['deleted_at']),
      hlc: serializer.fromJson<String>(json['hlc']),
      deviceId: serializer.fromJson<String>(json['device_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vehicle_id': serializer.toJson<String>(vehicleId),
      'spec_key': serializer.toJson<String>(specKey),
      'value_num': serializer.toJson<double?>(valueNum),
      'value_text': serializer.toJson<String?>(valueText),
      'unit': serializer.toJson<String?>(unit),
      'source_kind': serializer.toJson<String>(sourceKind),
      'source_ref': serializer.toJson<String?>(sourceRef),
      'valid_from': serializer.toJson<String>(validFrom),
      'valid_to': serializer.toJson<String?>(validTo),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'deleted_at': serializer.toJson<int?>(deletedAt),
      'hlc': serializer.toJson<String>(hlc),
      'device_id': serializer.toJson<String>(deviceId),
    };
  }

  VehicleSpec copyWith({
    String? id,
    String? vehicleId,
    String? specKey,
    Value<double?> valueNum = const Value.absent(),
    Value<String?> valueText = const Value.absent(),
    Value<String?> unit = const Value.absent(),
    String? sourceKind,
    Value<String?> sourceRef = const Value.absent(),
    String? validFrom,
    Value<String?> validTo = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? hlc,
    String? deviceId,
  }) => VehicleSpec(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    specKey: specKey ?? this.specKey,
    valueNum: valueNum.present ? valueNum.value : this.valueNum,
    valueText: valueText.present ? valueText.value : this.valueText,
    unit: unit.present ? unit.value : this.unit,
    sourceKind: sourceKind ?? this.sourceKind,
    sourceRef: sourceRef.present ? sourceRef.value : this.sourceRef,
    validFrom: validFrom ?? this.validFrom,
    validTo: validTo.present ? validTo.value : this.validTo,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    hlc: hlc ?? this.hlc,
    deviceId: deviceId ?? this.deviceId,
  );
  VehicleSpec copyWithCompanion(VehicleSpecsCompanion data) {
    return VehicleSpec(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      specKey: data.specKey.present ? data.specKey.value : this.specKey,
      valueNum: data.valueNum.present ? data.valueNum.value : this.valueNum,
      valueText: data.valueText.present ? data.valueText.value : this.valueText,
      unit: data.unit.present ? data.unit.value : this.unit,
      sourceKind: data.sourceKind.present
          ? data.sourceKind.value
          : this.sourceKind,
      sourceRef: data.sourceRef.present ? data.sourceRef.value : this.sourceRef,
      validFrom: data.validFrom.present ? data.validFrom.value : this.validFrom,
      validTo: data.validTo.present ? data.validTo.value : this.validTo,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VehicleSpec(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('specKey: $specKey, ')
          ..write('valueNum: $valueNum, ')
          ..write('valueText: $valueText, ')
          ..write('unit: $unit, ')
          ..write('sourceKind: $sourceKind, ')
          ..write('sourceRef: $sourceRef, ')
          ..write('validFrom: $validFrom, ')
          ..write('validTo: $validTo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    specKey,
    valueNum,
    valueText,
    unit,
    sourceKind,
    sourceRef,
    validFrom,
    validTo,
    createdAt,
    updatedAt,
    deletedAt,
    hlc,
    deviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VehicleSpec &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.specKey == this.specKey &&
          other.valueNum == this.valueNum &&
          other.valueText == this.valueText &&
          other.unit == this.unit &&
          other.sourceKind == this.sourceKind &&
          other.sourceRef == this.sourceRef &&
          other.validFrom == this.validFrom &&
          other.validTo == this.validTo &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.hlc == this.hlc &&
          other.deviceId == this.deviceId);
}

class VehicleSpecsCompanion extends UpdateCompanion<VehicleSpec> {
  final Value<String> id;
  final Value<String> vehicleId;
  final Value<String> specKey;
  final Value<double?> valueNum;
  final Value<String?> valueText;
  final Value<String?> unit;
  final Value<String> sourceKind;
  final Value<String?> sourceRef;
  final Value<String> validFrom;
  final Value<String?> validTo;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> hlc;
  final Value<String> deviceId;
  final Value<int> rowid;
  const VehicleSpecsCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.specKey = const Value.absent(),
    this.valueNum = const Value.absent(),
    this.valueText = const Value.absent(),
    this.unit = const Value.absent(),
    this.sourceKind = const Value.absent(),
    this.sourceRef = const Value.absent(),
    this.validFrom = const Value.absent(),
    this.validTo = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.hlc = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VehicleSpecsCompanion.insert({
    required String id,
    required String vehicleId,
    required String specKey,
    this.valueNum = const Value.absent(),
    this.valueText = const Value.absent(),
    this.unit = const Value.absent(),
    required String sourceKind,
    this.sourceRef = const Value.absent(),
    required String validFrom,
    this.validTo = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String hlc,
    required String deviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       vehicleId = Value(vehicleId),
       specKey = Value(specKey),
       sourceKind = Value(sourceKind),
       validFrom = Value(validFrom),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       hlc = Value(hlc),
       deviceId = Value(deviceId);
  static Insertable<VehicleSpec> custom({
    Expression<String>? id,
    Expression<String>? vehicleId,
    Expression<String>? specKey,
    Expression<double>? valueNum,
    Expression<String>? valueText,
    Expression<String>? unit,
    Expression<String>? sourceKind,
    Expression<String>? sourceRef,
    Expression<String>? validFrom,
    Expression<String>? validTo,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? hlc,
    Expression<String>? deviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (specKey != null) 'spec_key': specKey,
      if (valueNum != null) 'value_num': valueNum,
      if (valueText != null) 'value_text': valueText,
      if (unit != null) 'unit': unit,
      if (sourceKind != null) 'source_kind': sourceKind,
      if (sourceRef != null) 'source_ref': sourceRef,
      if (validFrom != null) 'valid_from': validFrom,
      if (validTo != null) 'valid_to': validTo,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (hlc != null) 'hlc': hlc,
      if (deviceId != null) 'device_id': deviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VehicleSpecsCompanion copyWith({
    Value<String>? id,
    Value<String>? vehicleId,
    Value<String>? specKey,
    Value<double?>? valueNum,
    Value<String?>? valueText,
    Value<String?>? unit,
    Value<String>? sourceKind,
    Value<String?>? sourceRef,
    Value<String>? validFrom,
    Value<String?>? validTo,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? hlc,
    Value<String>? deviceId,
    Value<int>? rowid,
  }) {
    return VehicleSpecsCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      specKey: specKey ?? this.specKey,
      valueNum: valueNum ?? this.valueNum,
      valueText: valueText ?? this.valueText,
      unit: unit ?? this.unit,
      sourceKind: sourceKind ?? this.sourceKind,
      sourceRef: sourceRef ?? this.sourceRef,
      validFrom: validFrom ?? this.validFrom,
      validTo: validTo ?? this.validTo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      hlc: hlc ?? this.hlc,
      deviceId: deviceId ?? this.deviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (specKey.present) {
      map['spec_key'] = Variable<String>(specKey.value);
    }
    if (valueNum.present) {
      map['value_num'] = Variable<double>(valueNum.value);
    }
    if (valueText.present) {
      map['value_text'] = Variable<String>(valueText.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (sourceKind.present) {
      map['source_kind'] = Variable<String>(sourceKind.value);
    }
    if (sourceRef.present) {
      map['source_ref'] = Variable<String>(sourceRef.value);
    }
    if (validFrom.present) {
      map['valid_from'] = Variable<String>(validFrom.value);
    }
    if (validTo.present) {
      map['valid_to'] = Variable<String>(validTo.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VehicleSpecsCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('specKey: $specKey, ')
          ..write('valueNum: $valueNum, ')
          ..write('valueText: $valueText, ')
          ..write('unit: $unit, ')
          ..write('sourceKind: $sourceKind, ')
          ..write('sourceRef: $sourceRef, ')
          ..write('validFrom: $validFrom, ')
          ..write('validTo: $validTo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$BaseRodaje extends GeneratedDatabase {
  _$BaseRodaje(QueryExecutor e) : super(e);
  $BaseRodajeManager get managers => $BaseRodajeManager(this);
  late final Vehicles vehicles = Vehicles(this);
  late final OdometerSegments odometerSegments = OdometerSegments(this);
  late final VSegmentBase vSegmentBase = VSegmentBase(this);
  late final Places places = Places(this);
  late final Entries entries = Entries(this);
  late final VTimeline vTimeline = VTimeline(this);
  late final Attachments attachments = Attachments(this);
  late final ChangeLog changeLog = ChangeLog(this);
  late final Index ixLogPending = Index(
    'ix_log_pending',
    'CREATE INDEX ix_log_pending ON change_log (seq) WHERE synced_at IS NULL',
  );
  late final Index ixLogRow = Index(
    'ix_log_row',
    'CREATE INDEX ix_log_row ON change_log (table_name, row_id)',
  );
  late final SyncConflicts syncConflicts = SyncConflicts(this);
  late final AppSettings appSettings = AppSettings(this);
  late final ReferenceValues referenceValues = ReferenceValues(this);
  late final Anomalies anomalies = Anomalies(this);
  late final Index uxAnomalyFp = Index(
    'ux_anomaly_fp',
    'CREATE UNIQUE INDEX ux_anomaly_fp ON anomalies (vehicle_id, fingerprint) WHERE deleted_at IS NULL',
  );
  late final AnomalyEvidence anomalyEvidence = AnomalyEvidence(this);
  late final MarketComparables marketComparables = MarketComparables(this);
  late final Procedures procedures = Procedures(this);
  late final Index uxProcedure = Index(
    'ux_procedure',
    'CREATE UNIQUE INDEX ux_procedure ON procedures (code, "action") WHERE deleted_at IS NULL',
  );
  late final MaintenanceTasks maintenanceTasks = MaintenanceTasks(this);
  late final Index ixTasksProcedure = Index(
    'ix_tasks_procedure',
    'CREATE INDEX ix_tasks_procedure ON maintenance_tasks (procedure_id, entry_id) WHERE deleted_at IS NULL',
  );
  late final ExpenseCategories expenseCategories = ExpenseCategories(this);
  late final CostLines costLines = CostLines(this);
  late final PartUsages partUsages = PartUsages(this);
  late final Index ixPartsKey = Index(
    'ix_parts_key',
    'CREATE INDEX ix_parts_key ON part_usages (part_key, position) WHERE deleted_at IS NULL',
  );
  late final MaintenancePlans maintenancePlans = MaintenancePlans(this);
  late final Index uxPlan = Index(
    'ux_plan',
    'CREATE UNIQUE INDEX ux_plan ON maintenance_plans (vehicle_id, procedure_id) WHERE deleted_at IS NULL AND is_active = 1',
  );
  late final Index ixCostEntry = Index(
    'ix_cost_entry',
    'CREATE INDEX ix_cost_entry ON cost_lines (entry_id) WHERE deleted_at IS NULL',
  );
  late final Index ixEntriesTimeline = Index(
    'ix_entries_timeline',
    'CREATE INDEX ix_entries_timeline ON entries (vehicle_id, occurred_on, day_seq, id) WHERE deleted_at IS NULL',
  );
  late final Index ixEntriesKind = Index(
    'ix_entries_kind',
    'CREATE INDEX ix_entries_kind ON entries (vehicle_id, kind, occurred_on) WHERE deleted_at IS NULL',
  );
  late final FuelFills fuelFills = FuelFills(this);
  late final MaintenanceDetails maintenanceDetails = MaintenanceDetails(this);
  late final AdditiveDetails additiveDetails = AdditiveDetails(this);
  late final WashDetails washDetails = WashDetails(this);
  late final IncidentDetails incidentDetails = IncidentDetails(this);
  late final VehicleSpecs vehicleSpecs = VehicleSpecs(this);
  late final Index uxSpecsCurrent = Index(
    'ux_specs_current',
    'CREATE UNIQUE INDEX ux_specs_current ON vehicle_specs (vehicle_id, spec_key) WHERE valid_to IS NULL AND deleted_at IS NULL',
  );
  late final Index uxSegmentSeq = Index(
    'ux_segment_seq',
    'CREATE UNIQUE INDEX ux_segment_seq ON odometer_segments (vehicle_id, seq) WHERE deleted_at IS NULL',
  );
  late final Index uxSegmentOpen = Index(
    'ux_segment_open',
    'CREATE UNIQUE INDEX ux_segment_open ON odometer_segments (vehicle_id) WHERE end_reading_m IS NULL AND deleted_at IS NULL',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    vehicles,
    odometerSegments,
    vSegmentBase,
    places,
    entries,
    vTimeline,
    attachments,
    changeLog,
    ixLogPending,
    ixLogRow,
    syncConflicts,
    appSettings,
    referenceValues,
    anomalies,
    uxAnomalyFp,
    anomalyEvidence,
    marketComparables,
    procedures,
    uxProcedure,
    maintenanceTasks,
    ixTasksProcedure,
    expenseCategories,
    costLines,
    partUsages,
    ixPartsKey,
    maintenancePlans,
    uxPlan,
    ixCostEntry,
    OnCreateQuery(
      'INSERT INTO expense_categories (code, name, cost_group, is_builtin) VALUES (\'fuel\', \'Combustible\', \'fuel\', 1), (\'lubricant\', \'Aceite y lubricantes\', \'maintenance\', 1), (\'part\', \'Repuestos\', \'maintenance\', 1), (\'labor\', \'Mano de obra\', \'maintenance\', 1), (\'tire\', \'Llantas\', \'maintenance\', 1), (\'additive\', \'Aditivos\', \'operation\', 1), (\'wash\', \'Lavadas\', \'operation\', 1), (\'parking\', \'Parqueadero\', \'operation\', 1), (\'toll\', \'Peajes\', \'operation\', 1), (\'accessory\', \'Accesorios\', \'ownership\', 1), (\'insurance\', \'SOAT y seguros\', \'ownership\', 1), (\'inspection\', \'Revisión técnico-mecánica\', \'ownership\', 1), (\'tax\', \'Impuestos\', \'ownership\', 1), (\'paperwork\', \'Trámites y matrícula\', \'ownership\', 1), (\'fine\', \'Multas\', \'ownership\', 1), (\'other\', \'Otros\', \'operation\', 1)',
    ),
    ixEntriesTimeline,
    ixEntriesKind,
    fuelFills,
    maintenanceDetails,
    additiveDetails,
    washDetails,
    incidentDetails,
    vehicleSpecs,
    uxSpecsCurrent,
    uxSegmentSeq,
    uxSegmentOpen,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'anomalies',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('anomaly_evidence', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('fuel_fills', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('maintenance_details', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('additive_details', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('wash_details', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('incident_details', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $VehiclesCreateCompanionBuilder =
    VehiclesCompanion Function({
      required String id,
      required String nickname,
      required String make,
      required String model,
      Value<int?> modelYear,
      Value<int?> displacementCc,
      Value<String?> engineType,
      Value<String?> fuelSystem,
      Value<String?> finalDrive,
      Value<String?> licensePlate,
      Value<String?> vin,
      Value<String?> acquiredOn,
      Value<int?> purchasePriceMinor,
      Value<String> currency,
      Value<String> status,
      Value<String?> soldOn,
      Value<int?> soldPriceMinor,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String hlc,
      required String deviceId,
      Value<int> rowid,
    });
typedef $VehiclesUpdateCompanionBuilder =
    VehiclesCompanion Function({
      Value<String> id,
      Value<String> nickname,
      Value<String> make,
      Value<String> model,
      Value<int?> modelYear,
      Value<int?> displacementCc,
      Value<String?> engineType,
      Value<String?> fuelSystem,
      Value<String?> finalDrive,
      Value<String?> licensePlate,
      Value<String?> vin,
      Value<String?> acquiredOn,
      Value<int?> purchasePriceMinor,
      Value<String> currency,
      Value<String> status,
      Value<String?> soldOn,
      Value<int?> soldPriceMinor,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> hlc,
      Value<String> deviceId,
      Value<int> rowid,
    });

final class $VehiclesReferences
    extends BaseReferences<_$BaseRodaje, Vehicles, Vehicle> {
  $VehiclesReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<OdometerSegments, List<OdometerSegment>>
  _odometerSegmentsRefsTable(_$BaseRodaje db) => MultiTypedResultKey.fromTable(
    db.odometerSegments,
    aliasName: 'vehicles__id__odometer_segments__vehicle_id',
  );

  $OdometerSegmentsProcessedTableManager get odometerSegmentsRefs {
    final manager = $OdometerSegmentsTableManager(
      $_db,
      $_db.odometerSegments,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _odometerSegmentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Entries, List<Entry>> _entriesRefsTable(
    _$BaseRodaje db,
  ) => MultiTypedResultKey.fromTable(
    db.entries,
    aliasName: 'vehicles__id__entries__vehicle_id',
  );

  $EntriesProcessedTableManager get entriesRefs {
    final manager = $EntriesTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_entriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Anomalies, List<Anomaly>> _anomaliesRefsTable(
    _$BaseRodaje db,
  ) => MultiTypedResultKey.fromTable(
    db.anomalies,
    aliasName: 'vehicles__id__anomalies__vehicle_id',
  );

  $AnomaliesProcessedTableManager get anomaliesRefs {
    final manager = $AnomaliesTableManager(
      $_db,
      $_db.anomalies,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_anomaliesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<MarketComparables, List<MarketComparable>>
  _marketComparablesRefsTable(_$BaseRodaje db) => MultiTypedResultKey.fromTable(
    db.marketComparables,
    aliasName: 'vehicles__id__market_comparables__vehicle_id',
  );

  $MarketComparablesProcessedTableManager get marketComparablesRefs {
    final manager = $MarketComparablesTableManager(
      $_db,
      $_db.marketComparables,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _marketComparablesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<MaintenancePlans, List<MaintenancePlan>>
  _maintenancePlansRefsTable(_$BaseRodaje db) => MultiTypedResultKey.fromTable(
    db.maintenancePlans,
    aliasName: 'vehicles__id__maintenance_plans__vehicle_id',
  );

  $MaintenancePlansProcessedTableManager get maintenancePlansRefs {
    final manager = $MaintenancePlansTableManager(
      $_db,
      $_db.maintenancePlans,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _maintenancePlansRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<VehicleSpecs, List<VehicleSpec>>
  _vehicleSpecsRefsTable(_$BaseRodaje db) => MultiTypedResultKey.fromTable(
    db.vehicleSpecs,
    aliasName: 'vehicles__id__vehicle_specs__vehicle_id',
  );

  $VehicleSpecsProcessedTableManager get vehicleSpecsRefs {
    final manager = $VehicleSpecsTableManager(
      $_db,
      $_db.vehicleSpecs,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_vehicleSpecsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $VehiclesFilterComposer extends Composer<_$BaseRodaje, Vehicles> {
  $VehiclesFilterComposer({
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

  ColumnFilters<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get make => $composableBuilder(
    column: $table.make,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modelYear => $composableBuilder(
    column: $table.modelYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get displacementCc => $composableBuilder(
    column: $table.displacementCc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get engineType => $composableBuilder(
    column: $table.engineType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fuelSystem => $composableBuilder(
    column: $table.fuelSystem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get finalDrive => $composableBuilder(
    column: $table.finalDrive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get licensePlate => $composableBuilder(
    column: $table.licensePlate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vin => $composableBuilder(
    column: $table.vin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get acquiredOn => $composableBuilder(
    column: $table.acquiredOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get purchasePriceMinor => $composableBuilder(
    column: $table.purchasePriceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get soldOn => $composableBuilder(
    column: $table.soldOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get soldPriceMinor => $composableBuilder(
    column: $table.soldPriceMinor,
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

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> odometerSegmentsRefs(
    Expression<bool> Function($OdometerSegmentsFilterComposer f) f,
  ) {
    final $OdometerSegmentsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.odometerSegments,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OdometerSegmentsFilterComposer(
            $db: $db,
            $table: $db.odometerSegments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> entriesRefs(
    Expression<bool> Function($EntriesFilterComposer f) f,
  ) {
    final $EntriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> anomaliesRefs(
    Expression<bool> Function($AnomaliesFilterComposer f) f,
  ) {
    final $AnomaliesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.anomalies,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AnomaliesFilterComposer(
            $db: $db,
            $table: $db.anomalies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> marketComparablesRefs(
    Expression<bool> Function($MarketComparablesFilterComposer f) f,
  ) {
    final $MarketComparablesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.marketComparables,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MarketComparablesFilterComposer(
            $db: $db,
            $table: $db.marketComparables,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> maintenancePlansRefs(
    Expression<bool> Function($MaintenancePlansFilterComposer f) f,
  ) {
    final $MaintenancePlansFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.maintenancePlans,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MaintenancePlansFilterComposer(
            $db: $db,
            $table: $db.maintenancePlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> vehicleSpecsRefs(
    Expression<bool> Function($VehicleSpecsFilterComposer f) f,
  ) {
    final $VehicleSpecsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vehicleSpecs,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $VehicleSpecsFilterComposer(
            $db: $db,
            $table: $db.vehicleSpecs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $VehiclesOrderingComposer extends Composer<_$BaseRodaje, Vehicles> {
  $VehiclesOrderingComposer({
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

  ColumnOrderings<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get make => $composableBuilder(
    column: $table.make,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modelYear => $composableBuilder(
    column: $table.modelYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get displacementCc => $composableBuilder(
    column: $table.displacementCc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get engineType => $composableBuilder(
    column: $table.engineType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fuelSystem => $composableBuilder(
    column: $table.fuelSystem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get finalDrive => $composableBuilder(
    column: $table.finalDrive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get licensePlate => $composableBuilder(
    column: $table.licensePlate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vin => $composableBuilder(
    column: $table.vin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get acquiredOn => $composableBuilder(
    column: $table.acquiredOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get purchasePriceMinor => $composableBuilder(
    column: $table.purchasePriceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get soldOn => $composableBuilder(
    column: $table.soldOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get soldPriceMinor => $composableBuilder(
    column: $table.soldPriceMinor,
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

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $VehiclesAnnotationComposer extends Composer<_$BaseRodaje, Vehicles> {
  $VehiclesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nickname =>
      $composableBuilder(column: $table.nickname, builder: (column) => column);

  GeneratedColumn<String> get make =>
      $composableBuilder(column: $table.make, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<int> get modelYear =>
      $composableBuilder(column: $table.modelYear, builder: (column) => column);

  GeneratedColumn<int> get displacementCc => $composableBuilder(
    column: $table.displacementCc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get engineType => $composableBuilder(
    column: $table.engineType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fuelSystem => $composableBuilder(
    column: $table.fuelSystem,
    builder: (column) => column,
  );

  GeneratedColumn<String> get finalDrive => $composableBuilder(
    column: $table.finalDrive,
    builder: (column) => column,
  );

  GeneratedColumn<String> get licensePlate => $composableBuilder(
    column: $table.licensePlate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get vin =>
      $composableBuilder(column: $table.vin, builder: (column) => column);

  GeneratedColumn<String> get acquiredOn => $composableBuilder(
    column: $table.acquiredOn,
    builder: (column) => column,
  );

  GeneratedColumn<int> get purchasePriceMinor => $composableBuilder(
    column: $table.purchasePriceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get soldOn =>
      $composableBuilder(column: $table.soldOn, builder: (column) => column);

  GeneratedColumn<int> get soldPriceMinor => $composableBuilder(
    column: $table.soldPriceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get hlc =>
      $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  Expression<T> odometerSegmentsRefs<T extends Object>(
    Expression<T> Function($OdometerSegmentsAnnotationComposer a) f,
  ) {
    final $OdometerSegmentsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.odometerSegments,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OdometerSegmentsAnnotationComposer(
            $db: $db,
            $table: $db.odometerSegments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> entriesRefs<T extends Object>(
    Expression<T> Function($EntriesAnnotationComposer a) f,
  ) {
    final $EntriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> anomaliesRefs<T extends Object>(
    Expression<T> Function($AnomaliesAnnotationComposer a) f,
  ) {
    final $AnomaliesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.anomalies,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AnomaliesAnnotationComposer(
            $db: $db,
            $table: $db.anomalies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> marketComparablesRefs<T extends Object>(
    Expression<T> Function($MarketComparablesAnnotationComposer a) f,
  ) {
    final $MarketComparablesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.marketComparables,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MarketComparablesAnnotationComposer(
            $db: $db,
            $table: $db.marketComparables,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> maintenancePlansRefs<T extends Object>(
    Expression<T> Function($MaintenancePlansAnnotationComposer a) f,
  ) {
    final $MaintenancePlansAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.maintenancePlans,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MaintenancePlansAnnotationComposer(
            $db: $db,
            $table: $db.maintenancePlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> vehicleSpecsRefs<T extends Object>(
    Expression<T> Function($VehicleSpecsAnnotationComposer a) f,
  ) {
    final $VehicleSpecsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vehicleSpecs,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $VehicleSpecsAnnotationComposer(
            $db: $db,
            $table: $db.vehicleSpecs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $VehiclesTableManager
    extends
        RootTableManager<
          _$BaseRodaje,
          Vehicles,
          Vehicle,
          $VehiclesFilterComposer,
          $VehiclesOrderingComposer,
          $VehiclesAnnotationComposer,
          $VehiclesCreateCompanionBuilder,
          $VehiclesUpdateCompanionBuilder,
          (Vehicle, $VehiclesReferences),
          Vehicle,
          PrefetchHooks Function({
            bool odometerSegmentsRefs,
            bool entriesRefs,
            bool anomaliesRefs,
            bool marketComparablesRefs,
            bool maintenancePlansRefs,
            bool vehicleSpecsRefs,
          })
        > {
  $VehiclesTableManager(_$BaseRodaje db, Vehicles table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $VehiclesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $VehiclesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $VehiclesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nickname = const Value.absent(),
                Value<String> make = const Value.absent(),
                Value<String> model = const Value.absent(),
                Value<int?> modelYear = const Value.absent(),
                Value<int?> displacementCc = const Value.absent(),
                Value<String?> engineType = const Value.absent(),
                Value<String?> fuelSystem = const Value.absent(),
                Value<String?> finalDrive = const Value.absent(),
                Value<String?> licensePlate = const Value.absent(),
                Value<String?> vin = const Value.absent(),
                Value<String?> acquiredOn = const Value.absent(),
                Value<int?> purchasePriceMinor = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> soldOn = const Value.absent(),
                Value<int?> soldPriceMinor = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> hlc = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehiclesCompanion(
                id: id,
                nickname: nickname,
                make: make,
                model: model,
                modelYear: modelYear,
                displacementCc: displacementCc,
                engineType: engineType,
                fuelSystem: fuelSystem,
                finalDrive: finalDrive,
                licensePlate: licensePlate,
                vin: vin,
                acquiredOn: acquiredOn,
                purchasePriceMinor: purchasePriceMinor,
                currency: currency,
                status: status,
                soldOn: soldOn,
                soldPriceMinor: soldPriceMinor,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nickname,
                required String make,
                required String model,
                Value<int?> modelYear = const Value.absent(),
                Value<int?> displacementCc = const Value.absent(),
                Value<String?> engineType = const Value.absent(),
                Value<String?> fuelSystem = const Value.absent(),
                Value<String?> finalDrive = const Value.absent(),
                Value<String?> licensePlate = const Value.absent(),
                Value<String?> vin = const Value.absent(),
                Value<String?> acquiredOn = const Value.absent(),
                Value<int?> purchasePriceMinor = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> soldOn = const Value.absent(),
                Value<int?> soldPriceMinor = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String hlc,
                required String deviceId,
                Value<int> rowid = const Value.absent(),
              }) => VehiclesCompanion.insert(
                id: id,
                nickname: nickname,
                make: make,
                model: model,
                modelYear: modelYear,
                displacementCc: displacementCc,
                engineType: engineType,
                fuelSystem: fuelSystem,
                finalDrive: finalDrive,
                licensePlate: licensePlate,
                vin: vin,
                acquiredOn: acquiredOn,
                purchasePriceMinor: purchasePriceMinor,
                currency: currency,
                status: status,
                soldOn: soldOn,
                soldPriceMinor: soldPriceMinor,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Vehicles, Vehicle>(table),
                  $VehiclesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                odometerSegmentsRefs = false,
                entriesRefs = false,
                anomaliesRefs = false,
                marketComparablesRefs = false,
                maintenancePlansRefs = false,
                vehicleSpecsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (odometerSegmentsRefs) db.odometerSegments,
                    if (entriesRefs) db.entries,
                    if (anomaliesRefs) db.anomalies,
                    if (marketComparablesRefs) db.marketComparables,
                    if (maintenancePlansRefs) db.maintenancePlans,
                    if (vehicleSpecsRefs) db.vehicleSpecs,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (odometerSegmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Vehicle,
                          Vehicles,
                          OdometerSegment,
                          OdometerSegments
                        >(
                          currentTable: table,
                          referencedTable: $VehiclesReferences
                              ._odometerSegmentsRefsTable(db),
                          managerFromTypedResult: (p0) => $VehiclesReferences(
                            db,
                            table,
                            p0,
                          ).odometerSegmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                      if (entriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Vehicle,
                          Vehicles,
                          Entry,
                          Entries
                        >(
                          currentTable: table,
                          referencedTable: $VehiclesReferences
                              ._entriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $VehiclesReferences(db, table, p0).entriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                      if (anomaliesRefs)
                        await $_getPrefetchedDataByColumns<
                          Vehicle,
                          Vehicles,
                          Anomaly,
                          Anomalies
                        >(
                          currentTable: table,
                          referencedTable: $VehiclesReferences
                              ._anomaliesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $VehiclesReferences(db, table, p0).anomaliesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                      if (marketComparablesRefs)
                        await $_getPrefetchedDataByColumns<
                          Vehicle,
                          Vehicles,
                          MarketComparable,
                          MarketComparables
                        >(
                          currentTable: table,
                          referencedTable: $VehiclesReferences
                              ._marketComparablesRefsTable(db),
                          managerFromTypedResult: (p0) => $VehiclesReferences(
                            db,
                            table,
                            p0,
                          ).marketComparablesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                      if (maintenancePlansRefs)
                        await $_getPrefetchedDataByColumns<
                          Vehicle,
                          Vehicles,
                          MaintenancePlan,
                          MaintenancePlans
                        >(
                          currentTable: table,
                          referencedTable: $VehiclesReferences
                              ._maintenancePlansRefsTable(db),
                          managerFromTypedResult: (p0) => $VehiclesReferences(
                            db,
                            table,
                            p0,
                          ).maintenancePlansRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                      if (vehicleSpecsRefs)
                        await $_getPrefetchedDataByColumns<
                          Vehicle,
                          Vehicles,
                          VehicleSpec,
                          VehicleSpecs
                        >(
                          currentTable: table,
                          referencedTable: $VehiclesReferences
                              ._vehicleSpecsRefsTable(db),
                          managerFromTypedResult: (p0) => $VehiclesReferences(
                            db,
                            table,
                            p0,
                          ).vehicleSpecsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $VehiclesProcessedTableManager =
    ProcessedTableManager<
      _$BaseRodaje,
      Vehicles,
      Vehicle,
      $VehiclesFilterComposer,
      $VehiclesOrderingComposer,
      $VehiclesAnnotationComposer,
      $VehiclesCreateCompanionBuilder,
      $VehiclesUpdateCompanionBuilder,
      (Vehicle, $VehiclesReferences),
      Vehicle,
      PrefetchHooks Function({
        bool odometerSegmentsRefs,
        bool entriesRefs,
        bool anomaliesRefs,
        bool marketComparablesRefs,
        bool maintenancePlansRefs,
        bool vehicleSpecsRefs,
      })
    >;
typedef $OdometerSegmentsCreateCompanionBuilder =
    OdometerSegmentsCompanion Function({
      required String id,
      required String vehicleId,
      required int seq,
      required String reason,
      required String startedOn,
      required int startReadingM,
      Value<int?> endReadingM,
      Value<int?> openingTotalM,
      Value<int> gapM,
      Value<String> gapStatus,
      Value<String?> note,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String hlc,
      required String deviceId,
      Value<int> rowid,
    });
typedef $OdometerSegmentsUpdateCompanionBuilder =
    OdometerSegmentsCompanion Function({
      Value<String> id,
      Value<String> vehicleId,
      Value<int> seq,
      Value<String> reason,
      Value<String> startedOn,
      Value<int> startReadingM,
      Value<int?> endReadingM,
      Value<int?> openingTotalM,
      Value<int> gapM,
      Value<String> gapStatus,
      Value<String?> note,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> hlc,
      Value<String> deviceId,
      Value<int> rowid,
    });

final class $OdometerSegmentsReferences
    extends BaseReferences<_$BaseRodaje, OdometerSegments, OdometerSegment> {
  $OdometerSegmentsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Vehicles _vehicleIdTable(_$BaseRodaje db) =>
      db.vehicles.createAlias('odometer_segments__vehicle_id__vehicles__id');

  $VehiclesProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<String>('vehicle_id')!;

    final manager = $VehiclesTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<Entries, List<Entry>> _entriesRefsTable(
    _$BaseRodaje db,
  ) => MultiTypedResultKey.fromTable(
    db.entries,
    aliasName: 'odometer_segments__id__entries__segment_id',
  );

  $EntriesProcessedTableManager get entriesRefs {
    final manager = $EntriesTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.segmentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_entriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $OdometerSegmentsFilterComposer
    extends Composer<_$BaseRodaje, OdometerSegments> {
  $OdometerSegmentsFilterComposer({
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

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startedOn => $composableBuilder(
    column: $table.startedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startReadingM => $composableBuilder(
    column: $table.startReadingM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endReadingM => $composableBuilder(
    column: $table.endReadingM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get openingTotalM => $composableBuilder(
    column: $table.openingTotalM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gapM => $composableBuilder(
    column: $table.gapM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gapStatus => $composableBuilder(
    column: $table.gapStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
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

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  $VehiclesFilterComposer get vehicleId {
    final $VehiclesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $VehiclesFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> entriesRefs(
    Expression<bool> Function($EntriesFilterComposer f) f,
  ) {
    final $EntriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.segmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $OdometerSegmentsOrderingComposer
    extends Composer<_$BaseRodaje, OdometerSegments> {
  $OdometerSegmentsOrderingComposer({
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

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startedOn => $composableBuilder(
    column: $table.startedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startReadingM => $composableBuilder(
    column: $table.startReadingM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endReadingM => $composableBuilder(
    column: $table.endReadingM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get openingTotalM => $composableBuilder(
    column: $table.openingTotalM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gapM => $composableBuilder(
    column: $table.gapM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gapStatus => $composableBuilder(
    column: $table.gapStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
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

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  $VehiclesOrderingComposer get vehicleId {
    final $VehiclesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $VehiclesOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $OdometerSegmentsAnnotationComposer
    extends Composer<_$BaseRodaje, OdometerSegments> {
  $OdometerSegmentsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get startedOn =>
      $composableBuilder(column: $table.startedOn, builder: (column) => column);

  GeneratedColumn<int> get startReadingM => $composableBuilder(
    column: $table.startReadingM,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endReadingM => $composableBuilder(
    column: $table.endReadingM,
    builder: (column) => column,
  );

  GeneratedColumn<int> get openingTotalM => $composableBuilder(
    column: $table.openingTotalM,
    builder: (column) => column,
  );

  GeneratedColumn<int> get gapM =>
      $composableBuilder(column: $table.gapM, builder: (column) => column);

  GeneratedColumn<String> get gapStatus =>
      $composableBuilder(column: $table.gapStatus, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get hlc =>
      $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  $VehiclesAnnotationComposer get vehicleId {
    final $VehiclesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $VehiclesAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> entriesRefs<T extends Object>(
    Expression<T> Function($EntriesAnnotationComposer a) f,
  ) {
    final $EntriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.segmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $OdometerSegmentsTableManager
    extends
        RootTableManager<
          _$BaseRodaje,
          OdometerSegments,
          OdometerSegment,
          $OdometerSegmentsFilterComposer,
          $OdometerSegmentsOrderingComposer,
          $OdometerSegmentsAnnotationComposer,
          $OdometerSegmentsCreateCompanionBuilder,
          $OdometerSegmentsUpdateCompanionBuilder,
          (OdometerSegment, $OdometerSegmentsReferences),
          OdometerSegment,
          PrefetchHooks Function({bool vehicleId, bool entriesRefs})
        > {
  $OdometerSegmentsTableManager(_$BaseRodaje db, OdometerSegments table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $OdometerSegmentsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $OdometerSegmentsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $OdometerSegmentsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<String> startedOn = const Value.absent(),
                Value<int> startReadingM = const Value.absent(),
                Value<int?> endReadingM = const Value.absent(),
                Value<int?> openingTotalM = const Value.absent(),
                Value<int> gapM = const Value.absent(),
                Value<String> gapStatus = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> hlc = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OdometerSegmentsCompanion(
                id: id,
                vehicleId: vehicleId,
                seq: seq,
                reason: reason,
                startedOn: startedOn,
                startReadingM: startReadingM,
                endReadingM: endReadingM,
                openingTotalM: openingTotalM,
                gapM: gapM,
                gapStatus: gapStatus,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String vehicleId,
                required int seq,
                required String reason,
                required String startedOn,
                required int startReadingM,
                Value<int?> endReadingM = const Value.absent(),
                Value<int?> openingTotalM = const Value.absent(),
                Value<int> gapM = const Value.absent(),
                Value<String> gapStatus = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String hlc,
                required String deviceId,
                Value<int> rowid = const Value.absent(),
              }) => OdometerSegmentsCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                seq: seq,
                reason: reason,
                startedOn: startedOn,
                startReadingM: startReadingM,
                endReadingM: endReadingM,
                openingTotalM: openingTotalM,
                gapM: gapM,
                gapStatus: gapStatus,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<OdometerSegments, OdometerSegment>(table),
                  $OdometerSegmentsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false, entriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (entriesRefs) db.entries],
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
                    if (vehicleId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.vehicleId,
                                referencedTable: $OdometerSegmentsReferences
                                    ._vehicleIdTable(db),
                                referencedColumn: $OdometerSegmentsReferences
                                    ._vehicleIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (entriesRefs)
                    await $_getPrefetchedDataByColumns<
                      OdometerSegment,
                      OdometerSegments,
                      Entry,
                      Entries
                    >(
                      currentTable: table,
                      referencedTable: $OdometerSegmentsReferences
                          ._entriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $OdometerSegmentsReferences(
                            db,
                            table,
                            p0,
                          ).entriesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'segment_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $OdometerSegmentsProcessedTableManager =
    ProcessedTableManager<
      _$BaseRodaje,
      OdometerSegments,
      OdometerSegment,
      $OdometerSegmentsFilterComposer,
      $OdometerSegmentsOrderingComposer,
      $OdometerSegmentsAnnotationComposer,
      $OdometerSegmentsCreateCompanionBuilder,
      $OdometerSegmentsUpdateCompanionBuilder,
      (OdometerSegment, $OdometerSegmentsReferences),
      OdometerSegment,
      PrefetchHooks Function({bool vehicleId, bool entriesRefs})
    >;
typedef $PlacesCreateCompanionBuilder =
    PlacesCompanion Function({
      required String id,
      required String kind,
      required String name,
      Value<String?> city,
      Value<String?> address,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String hlc,
      required String deviceId,
      Value<int> rowid,
    });
typedef $PlacesUpdateCompanionBuilder =
    PlacesCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<String> name,
      Value<String?> city,
      Value<String?> address,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> hlc,
      Value<String> deviceId,
      Value<int> rowid,
    });

final class $PlacesReferences
    extends BaseReferences<_$BaseRodaje, Places, Place> {
  $PlacesReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<Entries, List<Entry>> _entriesRefsTable(
    _$BaseRodaje db,
  ) => MultiTypedResultKey.fromTable(
    db.entries,
    aliasName: 'places__id__entries__place_id',
  );

  $EntriesProcessedTableManager get entriesRefs {
    final manager = $EntriesTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.placeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_entriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $PlacesFilterComposer extends Composer<_$BaseRodaje, Places> {
  $PlacesFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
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

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> entriesRefs(
    Expression<bool> Function($EntriesFilterComposer f) f,
  ) {
    final $EntriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.placeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $PlacesOrderingComposer extends Composer<_$BaseRodaje, Places> {
  $PlacesOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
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

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $PlacesAnnotationComposer extends Composer<_$BaseRodaje, Places> {
  $PlacesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get hlc =>
      $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  Expression<T> entriesRefs<T extends Object>(
    Expression<T> Function($EntriesAnnotationComposer a) f,
  ) {
    final $EntriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.placeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $PlacesTableManager
    extends
        RootTableManager<
          _$BaseRodaje,
          Places,
          Place,
          $PlacesFilterComposer,
          $PlacesOrderingComposer,
          $PlacesAnnotationComposer,
          $PlacesCreateCompanionBuilder,
          $PlacesUpdateCompanionBuilder,
          (Place, $PlacesReferences),
          Place,
          PrefetchHooks Function({bool entriesRefs})
        > {
  $PlacesTableManager(_$BaseRodaje db, Places table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PlacesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PlacesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PlacesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> city = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> hlc = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlacesCompanion(
                id: id,
                kind: kind,
                name: name,
                city: city,
                address: address,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required String name,
                Value<String?> city = const Value.absent(),
                Value<String?> address = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String hlc,
                required String deviceId,
                Value<int> rowid = const Value.absent(),
              }) => PlacesCompanion.insert(
                id: id,
                kind: kind,
                name: name,
                city: city,
                address: address,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Places, Place>(table),
                  $PlacesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({entriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (entriesRefs) db.entries],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (entriesRefs)
                    await $_getPrefetchedDataByColumns<
                      Place,
                      Places,
                      Entry,
                      Entries
                    >(
                      currentTable: table,
                      referencedTable: $PlacesReferences._entriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $PlacesReferences(db, table, p0).entriesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'place_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $PlacesProcessedTableManager =
    ProcessedTableManager<
      _$BaseRodaje,
      Places,
      Place,
      $PlacesFilterComposer,
      $PlacesOrderingComposer,
      $PlacesAnnotationComposer,
      $PlacesCreateCompanionBuilder,
      $PlacesUpdateCompanionBuilder,
      (Place, $PlacesReferences),
      Place,
      PrefetchHooks Function({bool entriesRefs})
    >;
typedef $EntriesCreateCompanionBuilder =
    EntriesCompanion Function({
      required String id,
      required String vehicleId,
      required String kind,
      required String occurredOn,
      Value<int?> occurredMin,
      Value<int> daySeq,
      Value<String?> segmentId,
      Value<int?> odometerM,
      Value<String?> placeId,
      Value<String?> title,
      Value<String?> note,
      Value<int> noteIsPrivate,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String hlc,
      required String deviceId,
      Value<String?> reviewJson,
      Value<int> rowid,
    });
typedef $EntriesUpdateCompanionBuilder =
    EntriesCompanion Function({
      Value<String> id,
      Value<String> vehicleId,
      Value<String> kind,
      Value<String> occurredOn,
      Value<int?> occurredMin,
      Value<int> daySeq,
      Value<String?> segmentId,
      Value<int?> odometerM,
      Value<String?> placeId,
      Value<String?> title,
      Value<String?> note,
      Value<int> noteIsPrivate,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> hlc,
      Value<String> deviceId,
      Value<String?> reviewJson,
      Value<int> rowid,
    });

final class $EntriesReferences
    extends BaseReferences<_$BaseRodaje, Entries, Entry> {
  $EntriesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Vehicles _vehicleIdTable(_$BaseRodaje db) =>
      db.vehicles.createAlias('entries__vehicle_id__vehicles__id');

  $VehiclesProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<String>('vehicle_id')!;

    final manager = $VehiclesTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static OdometerSegments _segmentIdTable(_$BaseRodaje db) => db
      .odometerSegments
      .createAlias('entries__segment_id__odometer_segments__id');

  $OdometerSegmentsProcessedTableManager? get segmentId {
    final $_column = $_itemColumn<String>('segment_id');
    if ($_column == null) return null;
    final manager = $OdometerSegmentsTableManager(
      $_db,
      $_db.odometerSegments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_segmentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Places _placeIdTable(_$BaseRodaje db) =>
      db.places.createAlias('entries__place_id__places__id');

  $PlacesProcessedTableManager? get placeId {
    final $_column = $_itemColumn<String>('place_id');
    if ($_column == null) return null;
    final manager = $PlacesTableManager(
      $_db,
      $_db.places,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_placeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<Attachments, List<Attachment>>
  _attachmentsRefsTable(_$BaseRodaje db) => MultiTypedResultKey.fromTable(
    db.attachments,
    aliasName: 'entries__id__attachments__entry_id',
  );

  $AttachmentsProcessedTableManager get attachmentsRefs {
    final manager = $AttachmentsTableManager(
      $_db,
      $_db.attachments,
    ).filter((f) => f.entryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_attachmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<AnomalyEvidence, List<AnomalyEvidenceData>>
  _anomalyEvidenceRefsTable(_$BaseRodaje db) => MultiTypedResultKey.fromTable(
    db.anomalyEvidence,
    aliasName: 'entries__id__anomaly_evidence__entry_id',
  );

  $AnomalyEvidenceProcessedTableManager get anomalyEvidenceRefs {
    final manager = $AnomalyEvidenceTableManager(
      $_db,
      $_db.anomalyEvidence,
    ).filter((f) => f.entryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _anomalyEvidenceRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<MaintenanceTasks, List<MaintenanceTask>>
  _maintenanceTasksRefsTable(_$BaseRodaje db) => MultiTypedResultKey.fromTable(
    db.maintenanceTasks,
    aliasName: 'entries__id__maintenance_tasks__entry_id',
  );

  $MaintenanceTasksProcessedTableManager get maintenanceTasksRefs {
    final manager = $MaintenanceTasksTableManager(
      $_db,
      $_db.maintenanceTasks,
    ).filter((f) => f.entryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _maintenanceTasksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<CostLines, List<CostLine>> _costLinesRefsTable(
    _$BaseRodaje db,
  ) => MultiTypedResultKey.fromTable(
    db.costLines,
    aliasName: 'entries__id__cost_lines__entry_id',
  );

  $CostLinesProcessedTableManager get costLinesRefs {
    final manager = $CostLinesTableManager(
      $_db,
      $_db.costLines,
    ).filter((f) => f.entryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_costLinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<PartUsages, List<PartUsage>> _partUsagesRefsTable(
    _$BaseRodaje db,
  ) => MultiTypedResultKey.fromTable(
    db.partUsages,
    aliasName: 'entries__id__part_usages__entry_id',
  );

  $PartUsagesProcessedTableManager get partUsagesRefs {
    final manager = $PartUsagesTableManager(
      $_db,
      $_db.partUsages,
    ).filter((f) => f.entryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_partUsagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<FuelFills, List<FuelFill>> _fuelFillsRefsTable(
    _$BaseRodaje db,
  ) => MultiTypedResultKey.fromTable(
    db.fuelFills,
    aliasName: 'entries__id__fuel_fills__entry_id',
  );

  $FuelFillsProcessedTableManager get fuelFillsRefs {
    final manager = $FuelFillsTableManager(
      $_db,
      $_db.fuelFills,
    ).filter((f) => f.entryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_fuelFillsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<MaintenanceDetails, List<MaintenanceDetail>>
  _maintenanceDetailsRefsTable(_$BaseRodaje db) =>
      MultiTypedResultKey.fromTable(
        db.maintenanceDetails,
        aliasName: 'entries__id__maintenance_details__entry_id',
      );

  $MaintenanceDetailsProcessedTableManager get maintenanceDetailsRefs {
    final manager = $MaintenanceDetailsTableManager(
      $_db,
      $_db.maintenanceDetails,
    ).filter((f) => f.entryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _maintenanceDetailsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<AdditiveDetails, List<AdditiveDetail>>
  _additiveDetailsRefsTable(_$BaseRodaje db) => MultiTypedResultKey.fromTable(
    db.additiveDetails,
    aliasName: 'entries__id__additive_details__entry_id',
  );

  $AdditiveDetailsProcessedTableManager get additiveDetailsRefs {
    final manager = $AdditiveDetailsTableManager(
      $_db,
      $_db.additiveDetails,
    ).filter((f) => f.entryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _additiveDetailsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<WashDetails, List<WashDetail>>
  _washDetailsRefsTable(_$BaseRodaje db) => MultiTypedResultKey.fromTable(
    db.washDetails,
    aliasName: 'entries__id__wash_details__entry_id',
  );

  $WashDetailsProcessedTableManager get washDetailsRefs {
    final manager = $WashDetailsTableManager(
      $_db,
      $_db.washDetails,
    ).filter((f) => f.entryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_washDetailsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $EntriesFilterComposer extends Composer<_$BaseRodaje, Entries> {
  $EntriesFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurredOn => $composableBuilder(
    column: $table.occurredOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredMin => $composableBuilder(
    column: $table.occurredMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get daySeq => $composableBuilder(
    column: $table.daySeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get odometerM => $composableBuilder(
    column: $table.odometerM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get noteIsPrivate => $composableBuilder(
    column: $table.noteIsPrivate,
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

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reviewJson => $composableBuilder(
    column: $table.reviewJson,
    builder: (column) => ColumnFilters(column),
  );

  $VehiclesFilterComposer get vehicleId {
    final $VehiclesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $VehiclesFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $OdometerSegmentsFilterComposer get segmentId {
    final $OdometerSegmentsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.segmentId,
      referencedTable: $db.odometerSegments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OdometerSegmentsFilterComposer(
            $db: $db,
            $table: $db.odometerSegments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $PlacesFilterComposer get placeId {
    final $PlacesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.placeId,
      referencedTable: $db.places,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PlacesFilterComposer(
            $db: $db,
            $table: $db.places,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> attachmentsRefs(
    Expression<bool> Function($AttachmentsFilterComposer f) f,
  ) {
    final $AttachmentsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AttachmentsFilterComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> anomalyEvidenceRefs(
    Expression<bool> Function($AnomalyEvidenceFilterComposer f) f,
  ) {
    final $AnomalyEvidenceFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.anomalyEvidence,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AnomalyEvidenceFilterComposer(
            $db: $db,
            $table: $db.anomalyEvidence,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> maintenanceTasksRefs(
    Expression<bool> Function($MaintenanceTasksFilterComposer f) f,
  ) {
    final $MaintenanceTasksFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.maintenanceTasks,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MaintenanceTasksFilterComposer(
            $db: $db,
            $table: $db.maintenanceTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> costLinesRefs(
    Expression<bool> Function($CostLinesFilterComposer f) f,
  ) {
    final $CostLinesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.costLines,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CostLinesFilterComposer(
            $db: $db,
            $table: $db.costLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> partUsagesRefs(
    Expression<bool> Function($PartUsagesFilterComposer f) f,
  ) {
    final $PartUsagesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.partUsages,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PartUsagesFilterComposer(
            $db: $db,
            $table: $db.partUsages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> fuelFillsRefs(
    Expression<bool> Function($FuelFillsFilterComposer f) f,
  ) {
    final $FuelFillsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fuelFills,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $FuelFillsFilterComposer(
            $db: $db,
            $table: $db.fuelFills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> maintenanceDetailsRefs(
    Expression<bool> Function($MaintenanceDetailsFilterComposer f) f,
  ) {
    final $MaintenanceDetailsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.maintenanceDetails,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MaintenanceDetailsFilterComposer(
            $db: $db,
            $table: $db.maintenanceDetails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> additiveDetailsRefs(
    Expression<bool> Function($AdditiveDetailsFilterComposer f) f,
  ) {
    final $AdditiveDetailsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.additiveDetails,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AdditiveDetailsFilterComposer(
            $db: $db,
            $table: $db.additiveDetails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> washDetailsRefs(
    Expression<bool> Function($WashDetailsFilterComposer f) f,
  ) {
    final $WashDetailsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.washDetails,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $WashDetailsFilterComposer(
            $db: $db,
            $table: $db.washDetails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $EntriesOrderingComposer extends Composer<_$BaseRodaje, Entries> {
  $EntriesOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurredOn => $composableBuilder(
    column: $table.occurredOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredMin => $composableBuilder(
    column: $table.occurredMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get daySeq => $composableBuilder(
    column: $table.daySeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get odometerM => $composableBuilder(
    column: $table.odometerM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get noteIsPrivate => $composableBuilder(
    column: $table.noteIsPrivate,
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

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reviewJson => $composableBuilder(
    column: $table.reviewJson,
    builder: (column) => ColumnOrderings(column),
  );

  $VehiclesOrderingComposer get vehicleId {
    final $VehiclesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $VehiclesOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $OdometerSegmentsOrderingComposer get segmentId {
    final $OdometerSegmentsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.segmentId,
      referencedTable: $db.odometerSegments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OdometerSegmentsOrderingComposer(
            $db: $db,
            $table: $db.odometerSegments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $PlacesOrderingComposer get placeId {
    final $PlacesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.placeId,
      referencedTable: $db.places,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PlacesOrderingComposer(
            $db: $db,
            $table: $db.places,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $EntriesAnnotationComposer extends Composer<_$BaseRodaje, Entries> {
  $EntriesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get occurredOn => $composableBuilder(
    column: $table.occurredOn,
    builder: (column) => column,
  );

  GeneratedColumn<int> get occurredMin => $composableBuilder(
    column: $table.occurredMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get daySeq =>
      $composableBuilder(column: $table.daySeq, builder: (column) => column);

  GeneratedColumn<int> get odometerM =>
      $composableBuilder(column: $table.odometerM, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get noteIsPrivate => $composableBuilder(
    column: $table.noteIsPrivate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get hlc =>
      $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get reviewJson => $composableBuilder(
    column: $table.reviewJson,
    builder: (column) => column,
  );

  $VehiclesAnnotationComposer get vehicleId {
    final $VehiclesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $VehiclesAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $OdometerSegmentsAnnotationComposer get segmentId {
    final $OdometerSegmentsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.segmentId,
      referencedTable: $db.odometerSegments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OdometerSegmentsAnnotationComposer(
            $db: $db,
            $table: $db.odometerSegments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $PlacesAnnotationComposer get placeId {
    final $PlacesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.placeId,
      referencedTable: $db.places,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PlacesAnnotationComposer(
            $db: $db,
            $table: $db.places,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> attachmentsRefs<T extends Object>(
    Expression<T> Function($AttachmentsAnnotationComposer a) f,
  ) {
    final $AttachmentsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AttachmentsAnnotationComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> anomalyEvidenceRefs<T extends Object>(
    Expression<T> Function($AnomalyEvidenceAnnotationComposer a) f,
  ) {
    final $AnomalyEvidenceAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.anomalyEvidence,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AnomalyEvidenceAnnotationComposer(
            $db: $db,
            $table: $db.anomalyEvidence,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> maintenanceTasksRefs<T extends Object>(
    Expression<T> Function($MaintenanceTasksAnnotationComposer a) f,
  ) {
    final $MaintenanceTasksAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.maintenanceTasks,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MaintenanceTasksAnnotationComposer(
            $db: $db,
            $table: $db.maintenanceTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> costLinesRefs<T extends Object>(
    Expression<T> Function($CostLinesAnnotationComposer a) f,
  ) {
    final $CostLinesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.costLines,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CostLinesAnnotationComposer(
            $db: $db,
            $table: $db.costLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> partUsagesRefs<T extends Object>(
    Expression<T> Function($PartUsagesAnnotationComposer a) f,
  ) {
    final $PartUsagesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.partUsages,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PartUsagesAnnotationComposer(
            $db: $db,
            $table: $db.partUsages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> fuelFillsRefs<T extends Object>(
    Expression<T> Function($FuelFillsAnnotationComposer a) f,
  ) {
    final $FuelFillsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fuelFills,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $FuelFillsAnnotationComposer(
            $db: $db,
            $table: $db.fuelFills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> maintenanceDetailsRefs<T extends Object>(
    Expression<T> Function($MaintenanceDetailsAnnotationComposer a) f,
  ) {
    final $MaintenanceDetailsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.maintenanceDetails,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MaintenanceDetailsAnnotationComposer(
            $db: $db,
            $table: $db.maintenanceDetails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> additiveDetailsRefs<T extends Object>(
    Expression<T> Function($AdditiveDetailsAnnotationComposer a) f,
  ) {
    final $AdditiveDetailsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.additiveDetails,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AdditiveDetailsAnnotationComposer(
            $db: $db,
            $table: $db.additiveDetails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> washDetailsRefs<T extends Object>(
    Expression<T> Function($WashDetailsAnnotationComposer a) f,
  ) {
    final $WashDetailsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.washDetails,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $WashDetailsAnnotationComposer(
            $db: $db,
            $table: $db.washDetails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $EntriesTableManager
    extends
        RootTableManager<
          _$BaseRodaje,
          Entries,
          Entry,
          $EntriesFilterComposer,
          $EntriesOrderingComposer,
          $EntriesAnnotationComposer,
          $EntriesCreateCompanionBuilder,
          $EntriesUpdateCompanionBuilder,
          (Entry, $EntriesReferences),
          Entry,
          PrefetchHooks Function({
            bool vehicleId,
            bool segmentId,
            bool placeId,
            bool attachmentsRefs,
            bool anomalyEvidenceRefs,
            bool maintenanceTasksRefs,
            bool costLinesRefs,
            bool partUsagesRefs,
            bool fuelFillsRefs,
            bool maintenanceDetailsRefs,
            bool additiveDetailsRefs,
            bool washDetailsRefs,
          })
        > {
  $EntriesTableManager(_$BaseRodaje db, Entries table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $EntriesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $EntriesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $EntriesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> occurredOn = const Value.absent(),
                Value<int?> occurredMin = const Value.absent(),
                Value<int> daySeq = const Value.absent(),
                Value<String?> segmentId = const Value.absent(),
                Value<int?> odometerM = const Value.absent(),
                Value<String?> placeId = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> noteIsPrivate = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> hlc = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String?> reviewJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntriesCompanion(
                id: id,
                vehicleId: vehicleId,
                kind: kind,
                occurredOn: occurredOn,
                occurredMin: occurredMin,
                daySeq: daySeq,
                segmentId: segmentId,
                odometerM: odometerM,
                placeId: placeId,
                title: title,
                note: note,
                noteIsPrivate: noteIsPrivate,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                reviewJson: reviewJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String vehicleId,
                required String kind,
                required String occurredOn,
                Value<int?> occurredMin = const Value.absent(),
                Value<int> daySeq = const Value.absent(),
                Value<String?> segmentId = const Value.absent(),
                Value<int?> odometerM = const Value.absent(),
                Value<String?> placeId = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> noteIsPrivate = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String hlc,
                required String deviceId,
                Value<String?> reviewJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntriesCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                kind: kind,
                occurredOn: occurredOn,
                occurredMin: occurredMin,
                daySeq: daySeq,
                segmentId: segmentId,
                odometerM: odometerM,
                placeId: placeId,
                title: title,
                note: note,
                noteIsPrivate: noteIsPrivate,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                reviewJson: reviewJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Entries, Entry>(table),
                  $EntriesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                vehicleId = false,
                segmentId = false,
                placeId = false,
                attachmentsRefs = false,
                anomalyEvidenceRefs = false,
                maintenanceTasksRefs = false,
                costLinesRefs = false,
                partUsagesRefs = false,
                fuelFillsRefs = false,
                maintenanceDetailsRefs = false,
                additiveDetailsRefs = false,
                washDetailsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (attachmentsRefs) db.attachments,
                    if (anomalyEvidenceRefs) db.anomalyEvidence,
                    if (maintenanceTasksRefs) db.maintenanceTasks,
                    if (costLinesRefs) db.costLines,
                    if (partUsagesRefs) db.partUsages,
                    if (fuelFillsRefs) db.fuelFills,
                    if (maintenanceDetailsRefs) db.maintenanceDetails,
                    if (additiveDetailsRefs) db.additiveDetails,
                    if (washDetailsRefs) db.washDetails,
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
                        if (vehicleId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.vehicleId,
                                    referencedTable: $EntriesReferences
                                        ._vehicleIdTable(db),
                                    referencedColumn: $EntriesReferences
                                        ._vehicleIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (segmentId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.segmentId,
                                    referencedTable: $EntriesReferences
                                        ._segmentIdTable(db),
                                    referencedColumn: $EntriesReferences
                                        ._segmentIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (placeId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.placeId,
                                    referencedTable: $EntriesReferences
                                        ._placeIdTable(db),
                                    referencedColumn: $EntriesReferences
                                        ._placeIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (attachmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Entry,
                          Entries,
                          Attachment,
                          Attachments
                        >(
                          currentTable: table,
                          referencedTable: $EntriesReferences
                              ._attachmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $EntriesReferences(db, table, p0).attachmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'entry_id',
                          typedResults: items,
                        ),
                      if (anomalyEvidenceRefs)
                        await $_getPrefetchedDataByColumns<
                          Entry,
                          Entries,
                          AnomalyEvidenceData,
                          AnomalyEvidence
                        >(
                          currentTable: table,
                          referencedTable: $EntriesReferences
                              ._anomalyEvidenceRefsTable(db),
                          managerFromTypedResult: (p0) => $EntriesReferences(
                            db,
                            table,
                            p0,
                          ).anomalyEvidenceRefs,
                          currentColumn: 'id',
                          referencedColumn: 'entry_id',
                          typedResults: items,
                        ),
                      if (maintenanceTasksRefs)
                        await $_getPrefetchedDataByColumns<
                          Entry,
                          Entries,
                          MaintenanceTask,
                          MaintenanceTasks
                        >(
                          currentTable: table,
                          referencedTable: $EntriesReferences
                              ._maintenanceTasksRefsTable(db),
                          managerFromTypedResult: (p0) => $EntriesReferences(
                            db,
                            table,
                            p0,
                          ).maintenanceTasksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'entry_id',
                          typedResults: items,
                        ),
                      if (costLinesRefs)
                        await $_getPrefetchedDataByColumns<
                          Entry,
                          Entries,
                          CostLine,
                          CostLines
                        >(
                          currentTable: table,
                          referencedTable: $EntriesReferences
                              ._costLinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $EntriesReferences(db, table, p0).costLinesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'entry_id',
                          typedResults: items,
                        ),
                      if (partUsagesRefs)
                        await $_getPrefetchedDataByColumns<
                          Entry,
                          Entries,
                          PartUsage,
                          PartUsages
                        >(
                          currentTable: table,
                          referencedTable: $EntriesReferences
                              ._partUsagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $EntriesReferences(db, table, p0).partUsagesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'entry_id',
                          typedResults: items,
                        ),
                      if (fuelFillsRefs)
                        await $_getPrefetchedDataByColumns<
                          Entry,
                          Entries,
                          FuelFill,
                          FuelFills
                        >(
                          currentTable: table,
                          referencedTable: $EntriesReferences
                              ._fuelFillsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $EntriesReferences(db, table, p0).fuelFillsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'entry_id',
                          typedResults: items,
                        ),
                      if (maintenanceDetailsRefs)
                        await $_getPrefetchedDataByColumns<
                          Entry,
                          Entries,
                          MaintenanceDetail,
                          MaintenanceDetails
                        >(
                          currentTable: table,
                          referencedTable: $EntriesReferences
                              ._maintenanceDetailsRefsTable(db),
                          managerFromTypedResult: (p0) => $EntriesReferences(
                            db,
                            table,
                            p0,
                          ).maintenanceDetailsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'entry_id',
                          typedResults: items,
                        ),
                      if (additiveDetailsRefs)
                        await $_getPrefetchedDataByColumns<
                          Entry,
                          Entries,
                          AdditiveDetail,
                          AdditiveDetails
                        >(
                          currentTable: table,
                          referencedTable: $EntriesReferences
                              ._additiveDetailsRefsTable(db),
                          managerFromTypedResult: (p0) => $EntriesReferences(
                            db,
                            table,
                            p0,
                          ).additiveDetailsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'entry_id',
                          typedResults: items,
                        ),
                      if (washDetailsRefs)
                        await $_getPrefetchedDataByColumns<
                          Entry,
                          Entries,
                          WashDetail,
                          WashDetails
                        >(
                          currentTable: table,
                          referencedTable: $EntriesReferences
                              ._washDetailsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $EntriesReferences(db, table, p0).washDetailsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'entry_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $EntriesProcessedTableManager =
    ProcessedTableManager<
      _$BaseRodaje,
      Entries,
      Entry,
      $EntriesFilterComposer,
      $EntriesOrderingComposer,
      $EntriesAnnotationComposer,
      $EntriesCreateCompanionBuilder,
      $EntriesUpdateCompanionBuilder,
      (Entry, $EntriesReferences),
      Entry,
      PrefetchHooks Function({
        bool vehicleId,
        bool segmentId,
        bool placeId,
        bool attachmentsRefs,
        bool anomalyEvidenceRefs,
        bool maintenanceTasksRefs,
        bool costLinesRefs,
        bool partUsagesRefs,
        bool fuelFillsRefs,
        bool maintenanceDetailsRefs,
        bool additiveDetailsRefs,
        bool washDetailsRefs,
      })
    >;
typedef $AttachmentsCreateCompanionBuilder =
    AttachmentsCompanion Function({
      required String id,
      required String entryId,
      required String sha256,
      required String mime,
      required int bytes,
      required String kind,
      Value<int> isSensitive,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String hlc,
      required String deviceId,
      Value<int> rowid,
    });
typedef $AttachmentsUpdateCompanionBuilder =
    AttachmentsCompanion Function({
      Value<String> id,
      Value<String> entryId,
      Value<String> sha256,
      Value<String> mime,
      Value<int> bytes,
      Value<String> kind,
      Value<int> isSensitive,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> hlc,
      Value<String> deviceId,
      Value<int> rowid,
    });

final class $AttachmentsReferences
    extends BaseReferences<_$BaseRodaje, Attachments, Attachment> {
  $AttachmentsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Entries _entryIdTable(_$BaseRodaje db) =>
      db.entries.createAlias('attachments__entry_id__entries__id');

  $EntriesProcessedTableManager get entryId {
    final $_column = $_itemColumn<String>('entry_id')!;

    final manager = $EntriesTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_entryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $AttachmentsFilterComposer extends Composer<_$BaseRodaje, Attachments> {
  $AttachmentsFilterComposer({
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

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isSensitive => $composableBuilder(
    column: $table.isSensitive,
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

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  $EntriesFilterComposer get entryId {
    final $EntriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AttachmentsOrderingComposer extends Composer<_$BaseRodaje, Attachments> {
  $AttachmentsOrderingComposer({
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

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isSensitive => $composableBuilder(
    column: $table.isSensitive,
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

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  $EntriesOrderingComposer get entryId {
    final $EntriesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesOrderingComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AttachmentsAnnotationComposer
    extends Composer<_$BaseRodaje, Attachments> {
  $AttachmentsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get mime =>
      $composableBuilder(column: $table.mime, builder: (column) => column);

  GeneratedColumn<int> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get isSensitive => $composableBuilder(
    column: $table.isSensitive,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get hlc =>
      $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  $EntriesAnnotationComposer get entryId {
    final $EntriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AttachmentsTableManager
    extends
        RootTableManager<
          _$BaseRodaje,
          Attachments,
          Attachment,
          $AttachmentsFilterComposer,
          $AttachmentsOrderingComposer,
          $AttachmentsAnnotationComposer,
          $AttachmentsCreateCompanionBuilder,
          $AttachmentsUpdateCompanionBuilder,
          (Attachment, $AttachmentsReferences),
          Attachment,
          PrefetchHooks Function({bool entryId})
        > {
  $AttachmentsTableManager(_$BaseRodaje db, Attachments table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AttachmentsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AttachmentsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AttachmentsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> entryId = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<String> mime = const Value.absent(),
                Value<int> bytes = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> isSensitive = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> hlc = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion(
                id: id,
                entryId: entryId,
                sha256: sha256,
                mime: mime,
                bytes: bytes,
                kind: kind,
                isSensitive: isSensitive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String entryId,
                required String sha256,
                required String mime,
                required int bytes,
                required String kind,
                Value<int> isSensitive = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String hlc,
                required String deviceId,
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion.insert(
                id: id,
                entryId: entryId,
                sha256: sha256,
                mime: mime,
                bytes: bytes,
                kind: kind,
                isSensitive: isSensitive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Attachments, Attachment>(table),
                  $AttachmentsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({entryId = false}) {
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
                    if (entryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.entryId,
                                referencedTable: $AttachmentsReferences
                                    ._entryIdTable(db),
                                referencedColumn: $AttachmentsReferences
                                    ._entryIdTable(db)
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

typedef $AttachmentsProcessedTableManager =
    ProcessedTableManager<
      _$BaseRodaje,
      Attachments,
      Attachment,
      $AttachmentsFilterComposer,
      $AttachmentsOrderingComposer,
      $AttachmentsAnnotationComposer,
      $AttachmentsCreateCompanionBuilder,
      $AttachmentsUpdateCompanionBuilder,
      (Attachment, $AttachmentsReferences),
      Attachment,
      PrefetchHooks Function({bool entryId})
    >;
typedef $ChangeLogCreateCompanionBuilder =
    ChangeLogCompanion Function({
      Value<int> seq,
      required String tableName$,
      required String rowId,
      required String op,
      Value<String?> beforeJson,
      Value<String?> afterJson,
      Value<String?> reason,
      required String hlc,
      required String deviceId,
      Value<int?> syncedAt,
    });
typedef $ChangeLogUpdateCompanionBuilder =
    ChangeLogCompanion Function({
      Value<int> seq,
      Value<String> tableName$,
      Value<String> rowId,
      Value<String> op,
      Value<String?> beforeJson,
      Value<String?> afterJson,
      Value<String?> reason,
      Value<String> hlc,
      Value<String> deviceId,
      Value<int?> syncedAt,
    });

class $ChangeLogFilterComposer extends Composer<_$BaseRodaje, ChangeLog> {
  $ChangeLogFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tableName$ => $composableBuilder(
    column: $table.tableName$,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get beforeJson => $composableBuilder(
    column: $table.beforeJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get afterJson => $composableBuilder(
    column: $table.afterJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $ChangeLogOrderingComposer extends Composer<_$BaseRodaje, ChangeLog> {
  $ChangeLogOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tableName$ => $composableBuilder(
    column: $table.tableName$,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get beforeJson => $composableBuilder(
    column: $table.beforeJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get afterJson => $composableBuilder(
    column: $table.afterJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ChangeLogAnnotationComposer extends Composer<_$BaseRodaje, ChangeLog> {
  $ChangeLogAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get tableName$ => $composableBuilder(
    column: $table.tableName$,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rowId =>
      $composableBuilder(column: $table.rowId, builder: (column) => column);

  GeneratedColumn<String> get op =>
      $composableBuilder(column: $table.op, builder: (column) => column);

  GeneratedColumn<String> get beforeJson => $composableBuilder(
    column: $table.beforeJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get afterJson =>
      $composableBuilder(column: $table.afterJson, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get hlc =>
      $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<int> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);
}

class $ChangeLogTableManager
    extends
        RootTableManager<
          _$BaseRodaje,
          ChangeLog,
          ChangeLogData,
          $ChangeLogFilterComposer,
          $ChangeLogOrderingComposer,
          $ChangeLogAnnotationComposer,
          $ChangeLogCreateCompanionBuilder,
          $ChangeLogUpdateCompanionBuilder,
          (
            ChangeLogData,
            BaseReferences<_$BaseRodaje, ChangeLog, ChangeLogData>,
          ),
          ChangeLogData,
          PrefetchHooks Function()
        > {
  $ChangeLogTableManager(_$BaseRodaje db, ChangeLog table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ChangeLogFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ChangeLogOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ChangeLogAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> tableName$ = const Value.absent(),
                Value<String> rowId = const Value.absent(),
                Value<String> op = const Value.absent(),
                Value<String?> beforeJson = const Value.absent(),
                Value<String?> afterJson = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String> hlc = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int?> syncedAt = const Value.absent(),
              }) => ChangeLogCompanion(
                seq: seq,
                tableName$: tableName$,
                rowId: rowId,
                op: op,
                beforeJson: beforeJson,
                afterJson: afterJson,
                reason: reason,
                hlc: hlc,
                deviceId: deviceId,
                syncedAt: syncedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String tableName$,
                required String rowId,
                required String op,
                Value<String?> beforeJson = const Value.absent(),
                Value<String?> afterJson = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                required String hlc,
                required String deviceId,
                Value<int?> syncedAt = const Value.absent(),
              }) => ChangeLogCompanion.insert(
                seq: seq,
                tableName$: tableName$,
                rowId: rowId,
                op: op,
                beforeJson: beforeJson,
                afterJson: afterJson,
                reason: reason,
                hlc: hlc,
                deviceId: deviceId,
                syncedAt: syncedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<ChangeLog, ChangeLogData>(table),
                  BaseReferences<_$BaseRodaje, ChangeLog, ChangeLogData>(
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

typedef $ChangeLogProcessedTableManager =
    ProcessedTableManager<
      _$BaseRodaje,
      ChangeLog,
      ChangeLogData,
      $ChangeLogFilterComposer,
      $ChangeLogOrderingComposer,
      $ChangeLogAnnotationComposer,
      $ChangeLogCreateCompanionBuilder,
      $ChangeLogUpdateCompanionBuilder,
      (ChangeLogData, BaseReferences<_$BaseRodaje, ChangeLog, ChangeLogData>),
      ChangeLogData,
      PrefetchHooks Function()
    >;
typedef $SyncConflictsCreateCompanionBuilder =
    SyncConflictsCompanion Function({
      required String id,
      required String tableName$,
      required String rowId,
      required String localJson,
      required String remoteJson,
      Value<String> status,
      required int createdAt,
      Value<int> rowid,
    });
typedef $SyncConflictsUpdateCompanionBuilder =
    SyncConflictsCompanion Function({
      Value<String> id,
      Value<String> tableName$,
      Value<String> rowId,
      Value<String> localJson,
      Value<String> remoteJson,
      Value<String> status,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $SyncConflictsFilterComposer
    extends Composer<_$BaseRodaje, SyncConflicts> {
  $SyncConflictsFilterComposer({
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

  ColumnFilters<String> get tableName$ => $composableBuilder(
    column: $table.tableName$,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localJson => $composableBuilder(
    column: $table.localJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteJson => $composableBuilder(
    column: $table.remoteJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $SyncConflictsOrderingComposer
    extends Composer<_$BaseRodaje, SyncConflicts> {
  $SyncConflictsOrderingComposer({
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

  ColumnOrderings<String> get tableName$ => $composableBuilder(
    column: $table.tableName$,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localJson => $composableBuilder(
    column: $table.localJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteJson => $composableBuilder(
    column: $table.remoteJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SyncConflictsAnnotationComposer
    extends Composer<_$BaseRodaje, SyncConflicts> {
  $SyncConflictsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tableName$ => $composableBuilder(
    column: $table.tableName$,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rowId =>
      $composableBuilder(column: $table.rowId, builder: (column) => column);

  GeneratedColumn<String> get localJson =>
      $composableBuilder(column: $table.localJson, builder: (column) => column);

  GeneratedColumn<String> get remoteJson => $composableBuilder(
    column: $table.remoteJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $SyncConflictsTableManager
    extends
        RootTableManager<
          _$BaseRodaje,
          SyncConflicts,
          SyncConflict,
          $SyncConflictsFilterComposer,
          $SyncConflictsOrderingComposer,
          $SyncConflictsAnnotationComposer,
          $SyncConflictsCreateCompanionBuilder,
          $SyncConflictsUpdateCompanionBuilder,
          (
            SyncConflict,
            BaseReferences<_$BaseRodaje, SyncConflicts, SyncConflict>,
          ),
          SyncConflict,
          PrefetchHooks Function()
        > {
  $SyncConflictsTableManager(_$BaseRodaje db, SyncConflicts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SyncConflictsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SyncConflictsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SyncConflictsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tableName$ = const Value.absent(),
                Value<String> rowId = const Value.absent(),
                Value<String> localJson = const Value.absent(),
                Value<String> remoteJson = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncConflictsCompanion(
                id: id,
                tableName$: tableName$,
                rowId: rowId,
                localJson: localJson,
                remoteJson: remoteJson,
                status: status,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tableName$,
                required String rowId,
                required String localJson,
                required String remoteJson,
                Value<String> status = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => SyncConflictsCompanion.insert(
                id: id,
                tableName$: tableName$,
                rowId: rowId,
                localJson: localJson,
                remoteJson: remoteJson,
                status: status,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<SyncConflicts, SyncConflict>(table),
                  BaseReferences<_$BaseRodaje, SyncConflicts, SyncConflict>(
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

typedef $SyncConflictsProcessedTableManager =
    ProcessedTableManager<
      _$BaseRodaje,
      SyncConflicts,
      SyncConflict,
      $SyncConflictsFilterComposer,
      $SyncConflictsOrderingComposer,
      $SyncConflictsAnnotationComposer,
      $SyncConflictsCreateCompanionBuilder,
      $SyncConflictsUpdateCompanionBuilder,
      (SyncConflict, BaseReferences<_$BaseRodaje, SyncConflicts, SyncConflict>),
      SyncConflict,
      PrefetchHooks Function()
    >;
typedef $AppSettingsCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String valueJson,
      Value<int> rowid,
    });
typedef $AppSettingsUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> valueJson,
      Value<int> rowid,
    });

class $AppSettingsFilterComposer extends Composer<_$BaseRodaje, AppSettings> {
  $AppSettingsFilterComposer({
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

  ColumnFilters<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $AppSettingsOrderingComposer extends Composer<_$BaseRodaje, AppSettings> {
  $AppSettingsOrderingComposer({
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

  ColumnOrderings<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AppSettingsAnnotationComposer
    extends Composer<_$BaseRodaje, AppSettings> {
  $AppSettingsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get valueJson =>
      $composableBuilder(column: $table.valueJson, builder: (column) => column);
}

class $AppSettingsTableManager
    extends
        RootTableManager<
          _$BaseRodaje,
          AppSettings,
          AppSetting,
          $AppSettingsFilterComposer,
          $AppSettingsOrderingComposer,
          $AppSettingsAnnotationComposer,
          $AppSettingsCreateCompanionBuilder,
          $AppSettingsUpdateCompanionBuilder,
          (AppSetting, BaseReferences<_$BaseRodaje, AppSettings, AppSetting>),
          AppSetting,
          PrefetchHooks Function()
        > {
  $AppSettingsTableManager(_$BaseRodaje db, AppSettings table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AppSettingsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AppSettingsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AppSettingsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> valueJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(
                key: key,
                valueJson: valueJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String valueJson,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                valueJson: valueJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AppSettings, AppSetting>(table),
                  BaseReferences<_$BaseRodaje, AppSettings, AppSetting>(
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

typedef $AppSettingsProcessedTableManager =
    ProcessedTableManager<
      _$BaseRodaje,
      AppSettings,
      AppSetting,
      $AppSettingsFilterComposer,
      $AppSettingsOrderingComposer,
      $AppSettingsAnnotationComposer,
      $AppSettingsCreateCompanionBuilder,
      $AppSettingsUpdateCompanionBuilder,
      (AppSetting, BaseReferences<_$BaseRodaje, AppSettings, AppSetting>),
      AppSetting,
      PrefetchHooks Function()
    >;
typedef $ReferenceValuesCreateCompanionBuilder =
    ReferenceValuesCompanion Function({
      required String id,
      Value<String?> make,
      Value<String?> model,
      Value<int?> yearFrom,
      Value<int?> yearTo,
      required String metric,
      required double low,
      required double high,
      required String sourceRef,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String hlc,
      required String deviceId,
      Value<int> rowid,
    });
typedef $ReferenceValuesUpdateCompanionBuilder =
    ReferenceValuesCompanion Function({
      Value<String> id,
      Value<String?> make,
      Value<String?> model,
      Value<int?> yearFrom,
      Value<int?> yearTo,
      Value<String> metric,
      Value<double> low,
      Value<double> high,
      Value<String> sourceRef,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> hlc,
      Value<String> deviceId,
      Value<int> rowid,
    });

class $ReferenceValuesFilterComposer
    extends Composer<_$BaseRodaje, ReferenceValues> {
  $ReferenceValuesFilterComposer({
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

  ColumnFilters<String> get make => $composableBuilder(
    column: $table.make,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get yearFrom => $composableBuilder(
    column: $table.yearFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get yearTo => $composableBuilder(
    column: $table.yearTo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metric => $composableBuilder(
    column: $table.metric,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get low => $composableBuilder(
    column: $table.low,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get high => $composableBuilder(
    column: $table.high,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceRef => $composableBuilder(
    column: $table.sourceRef,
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

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $ReferenceValuesOrderingComposer
    extends Composer<_$BaseRodaje, ReferenceValues> {
  $ReferenceValuesOrderingComposer({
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

  ColumnOrderings<String> get make => $composableBuilder(
    column: $table.make,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get yearFrom => $composableBuilder(
    column: $table.yearFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get yearTo => $composableBuilder(
    column: $table.yearTo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metric => $composableBuilder(
    column: $table.metric,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get low => $composableBuilder(
    column: $table.low,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get high => $composableBuilder(
    column: $table.high,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceRef => $composableBuilder(
    column: $table.sourceRef,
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

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ReferenceValuesAnnotationComposer
    extends Composer<_$BaseRodaje, ReferenceValues> {
  $ReferenceValuesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get make =>
      $composableBuilder(column: $table.make, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<int> get yearFrom =>
      $composableBuilder(column: $table.yearFrom, builder: (column) => column);

  GeneratedColumn<int> get yearTo =>
      $composableBuilder(column: $table.yearTo, builder: (column) => column);

  GeneratedColumn<String> get metric =>
      $composableBuilder(column: $table.metric, builder: (column) => column);

  GeneratedColumn<double> get low =>
      $composableBuilder(column: $table.low, builder: (column) => column);

  GeneratedColumn<double> get high =>
      $composableBuilder(column: $table.high, builder: (column) => column);

  GeneratedColumn<String> get sourceRef =>
      $composableBuilder(column: $table.sourceRef, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get hlc =>
      $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);
}

class $ReferenceValuesTableManager
    extends
        RootTableManager<
          _$BaseRodaje,
          ReferenceValues,
          ReferenceValue,
          $ReferenceValuesFilterComposer,
          $ReferenceValuesOrderingComposer,
          $ReferenceValuesAnnotationComposer,
          $ReferenceValuesCreateCompanionBuilder,
          $ReferenceValuesUpdateCompanionBuilder,
          (
            ReferenceValue,
            BaseReferences<_$BaseRodaje, ReferenceValues, ReferenceValue>,
          ),
          ReferenceValue,
          PrefetchHooks Function()
        > {
  $ReferenceValuesTableManager(_$BaseRodaje db, ReferenceValues table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ReferenceValuesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ReferenceValuesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ReferenceValuesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> make = const Value.absent(),
                Value<String?> model = const Value.absent(),
                Value<int?> yearFrom = const Value.absent(),
                Value<int?> yearTo = const Value.absent(),
                Value<String> metric = const Value.absent(),
                Value<double> low = const Value.absent(),
                Value<double> high = const Value.absent(),
                Value<String> sourceRef = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> hlc = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReferenceValuesCompanion(
                id: id,
                make: make,
                model: model,
                yearFrom: yearFrom,
                yearTo: yearTo,
                metric: metric,
                low: low,
                high: high,
                sourceRef: sourceRef,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> make = const Value.absent(),
                Value<String?> model = const Value.absent(),
                Value<int?> yearFrom = const Value.absent(),
                Value<int?> yearTo = const Value.absent(),
                required String metric,
                required double low,
                required double high,
                required String sourceRef,
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String hlc,
                required String deviceId,
                Value<int> rowid = const Value.absent(),
              }) => ReferenceValuesCompanion.insert(
                id: id,
                make: make,
                model: model,
                yearFrom: yearFrom,
                yearTo: yearTo,
                metric: metric,
                low: low,
                high: high,
                sourceRef: sourceRef,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<ReferenceValues, ReferenceValue>(table),
                  BaseReferences<_$BaseRodaje, ReferenceValues, ReferenceValue>(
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

typedef $ReferenceValuesProcessedTableManager =
    ProcessedTableManager<
      _$BaseRodaje,
      ReferenceValues,
      ReferenceValue,
      $ReferenceValuesFilterComposer,
      $ReferenceValuesOrderingComposer,
      $ReferenceValuesAnnotationComposer,
      $ReferenceValuesCreateCompanionBuilder,
      $ReferenceValuesUpdateCompanionBuilder,
      (
        ReferenceValue,
        BaseReferences<_$BaseRodaje, ReferenceValues, ReferenceValue>,
      ),
      ReferenceValue,
      PrefetchHooks Function()
    >;
typedef $AnomaliesCreateCompanionBuilder =
    AnomaliesCompanion Function({
      required String id,
      required String vehicleId,
      required String ruleCode,
      required int ruleVersion,
      required String fingerprint,
      required String level,
      required String computedJson,
      Value<String> status,
      Value<String?> dismissReason,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String hlc,
      required String deviceId,
      Value<int> rowid,
    });
typedef $AnomaliesUpdateCompanionBuilder =
    AnomaliesCompanion Function({
      Value<String> id,
      Value<String> vehicleId,
      Value<String> ruleCode,
      Value<int> ruleVersion,
      Value<String> fingerprint,
      Value<String> level,
      Value<String> computedJson,
      Value<String> status,
      Value<String?> dismissReason,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> hlc,
      Value<String> deviceId,
      Value<int> rowid,
    });

final class $AnomaliesReferences
    extends BaseReferences<_$BaseRodaje, Anomalies, Anomaly> {
  $AnomaliesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Vehicles _vehicleIdTable(_$BaseRodaje db) =>
      db.vehicles.createAlias('anomalies__vehicle_id__vehicles__id');

  $VehiclesProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<String>('vehicle_id')!;

    final manager = $VehiclesTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<AnomalyEvidence, List<AnomalyEvidenceData>>
  _anomalyEvidenceRefsTable(_$BaseRodaje db) => MultiTypedResultKey.fromTable(
    db.anomalyEvidence,
    aliasName: 'anomalies__id__anomaly_evidence__anomaly_id',
  );

  $AnomalyEvidenceProcessedTableManager get anomalyEvidenceRefs {
    final manager = $AnomalyEvidenceTableManager(
      $_db,
      $_db.anomalyEvidence,
    ).filter((f) => f.anomalyId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _anomalyEvidenceRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $AnomaliesFilterComposer extends Composer<_$BaseRodaje, Anomalies> {
  $AnomaliesFilterComposer({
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

  ColumnFilters<String> get ruleCode => $composableBuilder(
    column: $table.ruleCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ruleVersion => $composableBuilder(
    column: $table.ruleVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get computedJson => $composableBuilder(
    column: $table.computedJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dismissReason => $composableBuilder(
    column: $table.dismissReason,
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

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  $VehiclesFilterComposer get vehicleId {
    final $VehiclesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $VehiclesFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> anomalyEvidenceRefs(
    Expression<bool> Function($AnomalyEvidenceFilterComposer f) f,
  ) {
    final $AnomalyEvidenceFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.anomalyEvidence,
      getReferencedColumn: (t) => t.anomalyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AnomalyEvidenceFilterComposer(
            $db: $db,
            $table: $db.anomalyEvidence,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $AnomaliesOrderingComposer extends Composer<_$BaseRodaje, Anomalies> {
  $AnomaliesOrderingComposer({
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

  ColumnOrderings<String> get ruleCode => $composableBuilder(
    column: $table.ruleCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ruleVersion => $composableBuilder(
    column: $table.ruleVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get computedJson => $composableBuilder(
    column: $table.computedJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dismissReason => $composableBuilder(
    column: $table.dismissReason,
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

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  $VehiclesOrderingComposer get vehicleId {
    final $VehiclesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $VehiclesOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AnomaliesAnnotationComposer extends Composer<_$BaseRodaje, Anomalies> {
  $AnomaliesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ruleCode =>
      $composableBuilder(column: $table.ruleCode, builder: (column) => column);

  GeneratedColumn<int> get ruleVersion => $composableBuilder(
    column: $table.ruleVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get computedJson => $composableBuilder(
    column: $table.computedJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get dismissReason => $composableBuilder(
    column: $table.dismissReason,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get hlc =>
      $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  $VehiclesAnnotationComposer get vehicleId {
    final $VehiclesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $VehiclesAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> anomalyEvidenceRefs<T extends Object>(
    Expression<T> Function($AnomalyEvidenceAnnotationComposer a) f,
  ) {
    final $AnomalyEvidenceAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.anomalyEvidence,
      getReferencedColumn: (t) => t.anomalyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AnomalyEvidenceAnnotationComposer(
            $db: $db,
            $table: $db.anomalyEvidence,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $AnomaliesTableManager
    extends
        RootTableManager<
          _$BaseRodaje,
          Anomalies,
          Anomaly,
          $AnomaliesFilterComposer,
          $AnomaliesOrderingComposer,
          $AnomaliesAnnotationComposer,
          $AnomaliesCreateCompanionBuilder,
          $AnomaliesUpdateCompanionBuilder,
          (Anomaly, $AnomaliesReferences),
          Anomaly,
          PrefetchHooks Function({bool vehicleId, bool anomalyEvidenceRefs})
        > {
  $AnomaliesTableManager(_$BaseRodaje db, Anomalies table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AnomaliesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AnomaliesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AnomaliesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String> ruleCode = const Value.absent(),
                Value<int> ruleVersion = const Value.absent(),
                Value<String> fingerprint = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<String> computedJson = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> dismissReason = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> hlc = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnomaliesCompanion(
                id: id,
                vehicleId: vehicleId,
                ruleCode: ruleCode,
                ruleVersion: ruleVersion,
                fingerprint: fingerprint,
                level: level,
                computedJson: computedJson,
                status: status,
                dismissReason: dismissReason,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String vehicleId,
                required String ruleCode,
                required int ruleVersion,
                required String fingerprint,
                required String level,
                required String computedJson,
                Value<String> status = const Value.absent(),
                Value<String?> dismissReason = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String hlc,
                required String deviceId,
                Value<int> rowid = const Value.absent(),
              }) => AnomaliesCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                ruleCode: ruleCode,
                ruleVersion: ruleVersion,
                fingerprint: fingerprint,
                level: level,
                computedJson: computedJson,
                status: status,
                dismissReason: dismissReason,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Anomalies, Anomaly>(table),
                  $AnomaliesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({vehicleId = false, anomalyEvidenceRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (anomalyEvidenceRefs) db.anomalyEvidence,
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
                        if (vehicleId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.vehicleId,
                                    referencedTable: $AnomaliesReferences
                                        ._vehicleIdTable(db),
                                    referencedColumn: $AnomaliesReferences
                                        ._vehicleIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (anomalyEvidenceRefs)
                        await $_getPrefetchedDataByColumns<
                          Anomaly,
                          Anomalies,
                          AnomalyEvidenceData,
                          AnomalyEvidence
                        >(
                          currentTable: table,
                          referencedTable: $AnomaliesReferences
                              ._anomalyEvidenceRefsTable(db),
                          managerFromTypedResult: (p0) => $AnomaliesReferences(
                            db,
                            table,
                            p0,
                          ).anomalyEvidenceRefs,
                          currentColumn: 'id',
                          referencedColumn: 'anomaly_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $AnomaliesProcessedTableManager =
    ProcessedTableManager<
      _$BaseRodaje,
      Anomalies,
      Anomaly,
      $AnomaliesFilterComposer,
      $AnomaliesOrderingComposer,
      $AnomaliesAnnotationComposer,
      $AnomaliesCreateCompanionBuilder,
      $AnomaliesUpdateCompanionBuilder,
      (Anomaly, $AnomaliesReferences),
      Anomaly,
      PrefetchHooks Function({bool vehicleId, bool anomalyEvidenceRefs})
    >;
typedef $AnomalyEvidenceCreateCompanionBuilder =
    AnomalyEvidenceCompanion Function({
      required String anomalyId,
      required String entryId,
      required String role,
    });
typedef $AnomalyEvidenceUpdateCompanionBuilder =
    AnomalyEvidenceCompanion Function({
      Value<String> anomalyId,
      Value<String> entryId,
      Value<String> role,
    });

final class $AnomalyEvidenceReferences
    extends BaseReferences<_$BaseRodaje, AnomalyEvidence, AnomalyEvidenceData> {
  $AnomalyEvidenceReferences(super.$_db, super.$_table, super.$_typedResult);

  static Anomalies _anomalyIdTable(_$BaseRodaje db) =>
      db.anomalies.createAlias('anomaly_evidence__anomaly_id__anomalies__id');

  $AnomaliesProcessedTableManager get anomalyId {
    final $_column = $_itemColumn<String>('anomaly_id')!;

    final manager = $AnomaliesTableManager(
      $_db,
      $_db.anomalies,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_anomalyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Entries _entryIdTable(_$BaseRodaje db) =>
      db.entries.createAlias('anomaly_evidence__entry_id__entries__id');

  $EntriesProcessedTableManager get entryId {
    final $_column = $_itemColumn<String>('entry_id')!;

    final manager = $EntriesTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_entryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $AnomalyEvidenceFilterComposer
    extends Composer<_$BaseRodaje, AnomalyEvidence> {
  $AnomalyEvidenceFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  $AnomaliesFilterComposer get anomalyId {
    final $AnomaliesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anomalyId,
      referencedTable: $db.anomalies,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AnomaliesFilterComposer(
            $db: $db,
            $table: $db.anomalies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $EntriesFilterComposer get entryId {
    final $EntriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AnomalyEvidenceOrderingComposer
    extends Composer<_$BaseRodaje, AnomalyEvidence> {
  $AnomalyEvidenceOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  $AnomaliesOrderingComposer get anomalyId {
    final $AnomaliesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anomalyId,
      referencedTable: $db.anomalies,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AnomaliesOrderingComposer(
            $db: $db,
            $table: $db.anomalies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $EntriesOrderingComposer get entryId {
    final $EntriesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesOrderingComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AnomalyEvidenceAnnotationComposer
    extends Composer<_$BaseRodaje, AnomalyEvidence> {
  $AnomalyEvidenceAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  $AnomaliesAnnotationComposer get anomalyId {
    final $AnomaliesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anomalyId,
      referencedTable: $db.anomalies,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AnomaliesAnnotationComposer(
            $db: $db,
            $table: $db.anomalies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $EntriesAnnotationComposer get entryId {
    final $EntriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AnomalyEvidenceTableManager
    extends
        RootTableManager<
          _$BaseRodaje,
          AnomalyEvidence,
          AnomalyEvidenceData,
          $AnomalyEvidenceFilterComposer,
          $AnomalyEvidenceOrderingComposer,
          $AnomalyEvidenceAnnotationComposer,
          $AnomalyEvidenceCreateCompanionBuilder,
          $AnomalyEvidenceUpdateCompanionBuilder,
          (AnomalyEvidenceData, $AnomalyEvidenceReferences),
          AnomalyEvidenceData,
          PrefetchHooks Function({bool anomalyId, bool entryId})
        > {
  $AnomalyEvidenceTableManager(_$BaseRodaje db, AnomalyEvidence table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AnomalyEvidenceFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AnomalyEvidenceOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AnomalyEvidenceAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> anomalyId = const Value.absent(),
                Value<String> entryId = const Value.absent(),
                Value<String> role = const Value.absent(),
              }) => AnomalyEvidenceCompanion(
                anomalyId: anomalyId,
                entryId: entryId,
                role: role,
              ),
          createCompanionCallback:
              ({
                required String anomalyId,
                required String entryId,
                required String role,
              }) => AnomalyEvidenceCompanion.insert(
                anomalyId: anomalyId,
                entryId: entryId,
                role: role,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AnomalyEvidence, AnomalyEvidenceData>(table),
                  $AnomalyEvidenceReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({anomalyId = false, entryId = false}) {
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
                    if (anomalyId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.anomalyId,
                                referencedTable: $AnomalyEvidenceReferences
                                    ._anomalyIdTable(db),
                                referencedColumn: $AnomalyEvidenceReferences
                                    ._anomalyIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (entryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.entryId,
                                referencedTable: $AnomalyEvidenceReferences
                                    ._entryIdTable(db),
                                referencedColumn: $AnomalyEvidenceReferences
                                    ._entryIdTable(db)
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

typedef $AnomalyEvidenceProcessedTableManager =
    ProcessedTableManager<
      _$BaseRodaje,
      AnomalyEvidence,
      AnomalyEvidenceData,
      $AnomalyEvidenceFilterComposer,
      $AnomalyEvidenceOrderingComposer,
      $AnomalyEvidenceAnnotationComposer,
      $AnomalyEvidenceCreateCompanionBuilder,
      $AnomalyEvidenceUpdateCompanionBuilder,
      (AnomalyEvidenceData, $AnomalyEvidenceReferences),
      AnomalyEvidenceData,
      PrefetchHooks Function({bool anomalyId, bool entryId})
    >;
typedef $MarketComparablesCreateCompanionBuilder =
    MarketComparablesCompanion Function({
      required String id,
      required String vehicleId,
      required String seenOn,
      required int priceMinor,
      Value<int?> modelYear,
      Value<int?> odometerM,
      required String sourceRef,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String hlc,
      required String deviceId,
      Value<int> rowid,
    });
typedef $MarketComparablesUpdateCompanionBuilder =
    MarketComparablesCompanion Function({
      Value<String> id,
      Value<String> vehicleId,
      Value<String> seenOn,
      Value<int> priceMinor,
      Value<int?> modelYear,
      Value<int?> odometerM,
      Value<String> sourceRef,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> hlc,
      Value<String> deviceId,
      Value<int> rowid,
    });

final class $MarketComparablesReferences
    extends BaseReferences<_$BaseRodaje, MarketComparables, MarketComparable> {
  $MarketComparablesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Vehicles _vehicleIdTable(_$BaseRodaje db) =>
      db.vehicles.createAlias('market_comparables__vehicle_id__vehicles__id');

  $VehiclesProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<String>('vehicle_id')!;

    final manager = $VehiclesTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $MarketComparablesFilterComposer
    extends Composer<_$BaseRodaje, MarketComparables> {
  $MarketComparablesFilterComposer({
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

  ColumnFilters<String> get seenOn => $composableBuilder(
    column: $table.seenOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priceMinor => $composableBuilder(
    column: $table.priceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modelYear => $composableBuilder(
    column: $table.modelYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get odometerM => $composableBuilder(
    column: $table.odometerM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceRef => $composableBuilder(
    column: $table.sourceRef,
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

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  $VehiclesFilterComposer get vehicleId {
    final $VehiclesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $VehiclesFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MarketComparablesOrderingComposer
    extends Composer<_$BaseRodaje, MarketComparables> {
  $MarketComparablesOrderingComposer({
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

  ColumnOrderings<String> get seenOn => $composableBuilder(
    column: $table.seenOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceMinor => $composableBuilder(
    column: $table.priceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modelYear => $composableBuilder(
    column: $table.modelYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get odometerM => $composableBuilder(
    column: $table.odometerM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceRef => $composableBuilder(
    column: $table.sourceRef,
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

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  $VehiclesOrderingComposer get vehicleId {
    final $VehiclesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $VehiclesOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MarketComparablesAnnotationComposer
    extends Composer<_$BaseRodaje, MarketComparables> {
  $MarketComparablesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get seenOn =>
      $composableBuilder(column: $table.seenOn, builder: (column) => column);

  GeneratedColumn<int> get priceMinor => $composableBuilder(
    column: $table.priceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get modelYear =>
      $composableBuilder(column: $table.modelYear, builder: (column) => column);

  GeneratedColumn<int> get odometerM =>
      $composableBuilder(column: $table.odometerM, builder: (column) => column);

  GeneratedColumn<String> get sourceRef =>
      $composableBuilder(column: $table.sourceRef, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get hlc =>
      $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  $VehiclesAnnotationComposer get vehicleId {
    final $VehiclesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $VehiclesAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MarketComparablesTableManager
    extends
        RootTableManager<
          _$BaseRodaje,
          MarketComparables,
          MarketComparable,
          $MarketComparablesFilterComposer,
          $MarketComparablesOrderingComposer,
          $MarketComparablesAnnotationComposer,
          $MarketComparablesCreateCompanionBuilder,
          $MarketComparablesUpdateCompanionBuilder,
          (MarketComparable, $MarketComparablesReferences),
          MarketComparable,
          PrefetchHooks Function({bool vehicleId})
        > {
  $MarketComparablesTableManager(_$BaseRodaje db, MarketComparables table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $MarketComparablesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $MarketComparablesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $MarketComparablesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String> seenOn = const Value.absent(),
                Value<int> priceMinor = const Value.absent(),
                Value<int?> modelYear = const Value.absent(),
                Value<int?> odometerM = const Value.absent(),
                Value<String> sourceRef = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> hlc = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MarketComparablesCompanion(
                id: id,
                vehicleId: vehicleId,
                seenOn: seenOn,
                priceMinor: priceMinor,
                modelYear: modelYear,
                odometerM: odometerM,
                sourceRef: sourceRef,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String vehicleId,
                required String seenOn,
                required int priceMinor,
                Value<int?> modelYear = const Value.absent(),
                Value<int?> odometerM = const Value.absent(),
                required String sourceRef,
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String hlc,
                required String deviceId,
                Value<int> rowid = const Value.absent(),
              }) => MarketComparablesCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                seenOn: seenOn,
                priceMinor: priceMinor,
                modelYear: modelYear,
                odometerM: odometerM,
                sourceRef: sourceRef,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<MarketComparables, MarketComparable>(table),
                  $MarketComparablesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false}) {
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
                    if (vehicleId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.vehicleId,
                                referencedTable: $MarketComparablesReferences
                                    ._vehicleIdTable(db),
                                referencedColumn: $MarketComparablesReferences
                                    ._vehicleIdTable(db)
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

typedef $MarketComparablesProcessedTableManager =
    ProcessedTableManager<
      _$BaseRodaje,
      MarketComparables,
      MarketComparable,
      $MarketComparablesFilterComposer,
      $MarketComparablesOrderingComposer,
      $MarketComparablesAnnotationComposer,
      $MarketComparablesCreateCompanionBuilder,
      $MarketComparablesUpdateCompanionBuilder,
      (MarketComparable, $MarketComparablesReferences),
      MarketComparable,
      PrefetchHooks Function({bool vehicleId})
    >;
typedef $ProceduresCreateCompanionBuilder =
    ProceduresCompanion Function({
      required String id,
      required String code,
      required String name,
      required String action,
      Value<String?> appliesWhen,
      Value<int> isSafety,
      Value<int> isBuiltin,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String hlc,
      required String deviceId,
      Value<int> rowid,
    });
typedef $ProceduresUpdateCompanionBuilder =
    ProceduresCompanion Function({
      Value<String> id,
      Value<String> code,
      Value<String> name,
      Value<String> action,
      Value<String?> appliesWhen,
      Value<int> isSafety,
      Value<int> isBuiltin,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> hlc,
      Value<String> deviceId,
      Value<int> rowid,
    });

final class $ProceduresReferences
    extends BaseReferences<_$BaseRodaje, Procedures, Procedure> {
  $ProceduresReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<MaintenanceTasks, List<MaintenanceTask>>
  _maintenanceTasksRefsTable(_$BaseRodaje db) => MultiTypedResultKey.fromTable(
    db.maintenanceTasks,
    aliasName: 'procedures__id__maintenance_tasks__procedure_id',
  );

  $MaintenanceTasksProcessedTableManager get maintenanceTasksRefs {
    final manager = $MaintenanceTasksTableManager(
      $_db,
      $_db.maintenanceTasks,
    ).filter((f) => f.procedureId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _maintenanceTasksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<MaintenancePlans, List<MaintenancePlan>>
  _maintenancePlansRefsTable(_$BaseRodaje db) => MultiTypedResultKey.fromTable(
    db.maintenancePlans,
    aliasName: 'procedures__id__maintenance_plans__procedure_id',
  );

  $MaintenancePlansProcessedTableManager get maintenancePlansRefs {
    final manager = $MaintenancePlansTableManager(
      $_db,
      $_db.maintenancePlans,
    ).filter((f) => f.procedureId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _maintenancePlansRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $ProceduresFilterComposer extends Composer<_$BaseRodaje, Procedures> {
  $ProceduresFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appliesWhen => $composableBuilder(
    column: $table.appliesWhen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isSafety => $composableBuilder(
    column: $table.isSafety,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isBuiltin => $composableBuilder(
    column: $table.isBuiltin,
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

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> maintenanceTasksRefs(
    Expression<bool> Function($MaintenanceTasksFilterComposer f) f,
  ) {
    final $MaintenanceTasksFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.maintenanceTasks,
      getReferencedColumn: (t) => t.procedureId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MaintenanceTasksFilterComposer(
            $db: $db,
            $table: $db.maintenanceTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> maintenancePlansRefs(
    Expression<bool> Function($MaintenancePlansFilterComposer f) f,
  ) {
    final $MaintenancePlansFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.maintenancePlans,
      getReferencedColumn: (t) => t.procedureId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MaintenancePlansFilterComposer(
            $db: $db,
            $table: $db.maintenancePlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $ProceduresOrderingComposer extends Composer<_$BaseRodaje, Procedures> {
  $ProceduresOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appliesWhen => $composableBuilder(
    column: $table.appliesWhen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isSafety => $composableBuilder(
    column: $table.isSafety,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isBuiltin => $composableBuilder(
    column: $table.isBuiltin,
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

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ProceduresAnnotationComposer extends Composer<_$BaseRodaje, Procedures> {
  $ProceduresAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get appliesWhen => $composableBuilder(
    column: $table.appliesWhen,
    builder: (column) => column,
  );

  GeneratedColumn<int> get isSafety =>
      $composableBuilder(column: $table.isSafety, builder: (column) => column);

  GeneratedColumn<int> get isBuiltin =>
      $composableBuilder(column: $table.isBuiltin, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get hlc =>
      $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  Expression<T> maintenanceTasksRefs<T extends Object>(
    Expression<T> Function($MaintenanceTasksAnnotationComposer a) f,
  ) {
    final $MaintenanceTasksAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.maintenanceTasks,
      getReferencedColumn: (t) => t.procedureId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MaintenanceTasksAnnotationComposer(
            $db: $db,
            $table: $db.maintenanceTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> maintenancePlansRefs<T extends Object>(
    Expression<T> Function($MaintenancePlansAnnotationComposer a) f,
  ) {
    final $MaintenancePlansAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.maintenancePlans,
      getReferencedColumn: (t) => t.procedureId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MaintenancePlansAnnotationComposer(
            $db: $db,
            $table: $db.maintenancePlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $ProceduresTableManager
    extends
        RootTableManager<
          _$BaseRodaje,
          Procedures,
          Procedure,
          $ProceduresFilterComposer,
          $ProceduresOrderingComposer,
          $ProceduresAnnotationComposer,
          $ProceduresCreateCompanionBuilder,
          $ProceduresUpdateCompanionBuilder,
          (Procedure, $ProceduresReferences),
          Procedure,
          PrefetchHooks Function({
            bool maintenanceTasksRefs,
            bool maintenancePlansRefs,
          })
        > {
  $ProceduresTableManager(_$BaseRodaje db, Procedures table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ProceduresFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ProceduresOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ProceduresAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<String?> appliesWhen = const Value.absent(),
                Value<int> isSafety = const Value.absent(),
                Value<int> isBuiltin = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> hlc = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProceduresCompanion(
                id: id,
                code: code,
                name: name,
                action: action,
                appliesWhen: appliesWhen,
                isSafety: isSafety,
                isBuiltin: isBuiltin,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String code,
                required String name,
                required String action,
                Value<String?> appliesWhen = const Value.absent(),
                Value<int> isSafety = const Value.absent(),
                Value<int> isBuiltin = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String hlc,
                required String deviceId,
                Value<int> rowid = const Value.absent(),
              }) => ProceduresCompanion.insert(
                id: id,
                code: code,
                name: name,
                action: action,
                appliesWhen: appliesWhen,
                isSafety: isSafety,
                isBuiltin: isBuiltin,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Procedures, Procedure>(table),
                  $ProceduresReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({maintenanceTasksRefs = false, maintenancePlansRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (maintenanceTasksRefs) db.maintenanceTasks,
                    if (maintenancePlansRefs) db.maintenancePlans,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (maintenanceTasksRefs)
                        await $_getPrefetchedDataByColumns<
                          Procedure,
                          Procedures,
                          MaintenanceTask,
                          MaintenanceTasks
                        >(
                          currentTable: table,
                          referencedTable: $ProceduresReferences
                              ._maintenanceTasksRefsTable(db),
                          managerFromTypedResult: (p0) => $ProceduresReferences(
                            db,
                            table,
                            p0,
                          ).maintenanceTasksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'procedure_id',
                          typedResults: items,
                        ),
                      if (maintenancePlansRefs)
                        await $_getPrefetchedDataByColumns<
                          Procedure,
                          Procedures,
                          MaintenancePlan,
                          MaintenancePlans
                        >(
                          currentTable: table,
                          referencedTable: $ProceduresReferences
                              ._maintenancePlansRefsTable(db),
                          managerFromTypedResult: (p0) => $ProceduresReferences(
                            db,
                            table,
                            p0,
                          ).maintenancePlansRefs,
                          currentColumn: 'id',
                          referencedColumn: 'procedure_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $ProceduresProcessedTableManager =
    ProcessedTableManager<
      _$BaseRodaje,
      Procedures,
      Procedure,
      $ProceduresFilterComposer,
      $ProceduresOrderingComposer,
      $ProceduresAnnotationComposer,
      $ProceduresCreateCompanionBuilder,
      $ProceduresUpdateCompanionBuilder,
      (Procedure, $ProceduresReferences),
      Procedure,
      PrefetchHooks Function({
        bool maintenanceTasksRefs,
        bool maintenancePlansRefs,
      })
    >;
typedef $MaintenanceTasksCreateCompanionBuilder =
    MaintenanceTasksCompanion Function({
      required String id,
      required String entryId,
      required String procedureId,
      Value<String?> finding,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String hlc,
      required String deviceId,
      Value<int> rowid,
    });
typedef $MaintenanceTasksUpdateCompanionBuilder =
    MaintenanceTasksCompanion Function({
      Value<String> id,
      Value<String> entryId,
      Value<String> procedureId,
      Value<String?> finding,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> hlc,
      Value<String> deviceId,
      Value<int> rowid,
    });

final class $MaintenanceTasksReferences
    extends BaseReferences<_$BaseRodaje, MaintenanceTasks, MaintenanceTask> {
  $MaintenanceTasksReferences(super.$_db, super.$_table, super.$_typedResult);

  static Entries _entryIdTable(_$BaseRodaje db) =>
      db.entries.createAlias('maintenance_tasks__entry_id__entries__id');

  $EntriesProcessedTableManager get entryId {
    final $_column = $_itemColumn<String>('entry_id')!;

    final manager = $EntriesTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_entryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Procedures _procedureIdTable(_$BaseRodaje db) => db.procedures
      .createAlias('maintenance_tasks__procedure_id__procedures__id');

  $ProceduresProcessedTableManager get procedureId {
    final $_column = $_itemColumn<String>('procedure_id')!;

    final manager = $ProceduresTableManager(
      $_db,
      $_db.procedures,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_procedureIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $MaintenanceTasksFilterComposer
    extends Composer<_$BaseRodaje, MaintenanceTasks> {
  $MaintenanceTasksFilterComposer({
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

  ColumnFilters<String> get finding => $composableBuilder(
    column: $table.finding,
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

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  $EntriesFilterComposer get entryId {
    final $EntriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $ProceduresFilterComposer get procedureId {
    final $ProceduresFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.procedureId,
      referencedTable: $db.procedures,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProceduresFilterComposer(
            $db: $db,
            $table: $db.procedures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MaintenanceTasksOrderingComposer
    extends Composer<_$BaseRodaje, MaintenanceTasks> {
  $MaintenanceTasksOrderingComposer({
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

  ColumnOrderings<String> get finding => $composableBuilder(
    column: $table.finding,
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

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  $EntriesOrderingComposer get entryId {
    final $EntriesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesOrderingComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $ProceduresOrderingComposer get procedureId {
    final $ProceduresOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.procedureId,
      referencedTable: $db.procedures,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProceduresOrderingComposer(
            $db: $db,
            $table: $db.procedures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MaintenanceTasksAnnotationComposer
    extends Composer<_$BaseRodaje, MaintenanceTasks> {
  $MaintenanceTasksAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get finding =>
      $composableBuilder(column: $table.finding, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get hlc =>
      $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  $EntriesAnnotationComposer get entryId {
    final $EntriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $ProceduresAnnotationComposer get procedureId {
    final $ProceduresAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.procedureId,
      referencedTable: $db.procedures,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProceduresAnnotationComposer(
            $db: $db,
            $table: $db.procedures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MaintenanceTasksTableManager
    extends
        RootTableManager<
          _$BaseRodaje,
          MaintenanceTasks,
          MaintenanceTask,
          $MaintenanceTasksFilterComposer,
          $MaintenanceTasksOrderingComposer,
          $MaintenanceTasksAnnotationComposer,
          $MaintenanceTasksCreateCompanionBuilder,
          $MaintenanceTasksUpdateCompanionBuilder,
          (MaintenanceTask, $MaintenanceTasksReferences),
          MaintenanceTask,
          PrefetchHooks Function({bool entryId, bool procedureId})
        > {
  $MaintenanceTasksTableManager(_$BaseRodaje db, MaintenanceTasks table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $MaintenanceTasksFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $MaintenanceTasksOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $MaintenanceTasksAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> entryId = const Value.absent(),
                Value<String> procedureId = const Value.absent(),
                Value<String?> finding = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> hlc = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MaintenanceTasksCompanion(
                id: id,
                entryId: entryId,
                procedureId: procedureId,
                finding: finding,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String entryId,
                required String procedureId,
                Value<String?> finding = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String hlc,
                required String deviceId,
                Value<int> rowid = const Value.absent(),
              }) => MaintenanceTasksCompanion.insert(
                id: id,
                entryId: entryId,
                procedureId: procedureId,
                finding: finding,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<MaintenanceTasks, MaintenanceTask>(table),
                  $MaintenanceTasksReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({entryId = false, procedureId = false}) {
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
                    if (entryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.entryId,
                                referencedTable: $MaintenanceTasksReferences
                                    ._entryIdTable(db),
                                referencedColumn: $MaintenanceTasksReferences
                                    ._entryIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (procedureId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.procedureId,
                                referencedTable: $MaintenanceTasksReferences
                                    ._procedureIdTable(db),
                                referencedColumn: $MaintenanceTasksReferences
                                    ._procedureIdTable(db)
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

typedef $MaintenanceTasksProcessedTableManager =
    ProcessedTableManager<
      _$BaseRodaje,
      MaintenanceTasks,
      MaintenanceTask,
      $MaintenanceTasksFilterComposer,
      $MaintenanceTasksOrderingComposer,
      $MaintenanceTasksAnnotationComposer,
      $MaintenanceTasksCreateCompanionBuilder,
      $MaintenanceTasksUpdateCompanionBuilder,
      (MaintenanceTask, $MaintenanceTasksReferences),
      MaintenanceTask,
      PrefetchHooks Function({bool entryId, bool procedureId})
    >;
typedef $ExpenseCategoriesCreateCompanionBuilder =
    ExpenseCategoriesCompanion Function({
      required String code,
      required String name,
      required String costGroup,
      Value<int> isBuiltin,
      Value<int> rowid,
    });
typedef $ExpenseCategoriesUpdateCompanionBuilder =
    ExpenseCategoriesCompanion Function({
      Value<String> code,
      Value<String> name,
      Value<String> costGroup,
      Value<int> isBuiltin,
      Value<int> rowid,
    });

final class $ExpenseCategoriesReferences
    extends BaseReferences<_$BaseRodaje, ExpenseCategories, ExpenseCategory> {
  $ExpenseCategoriesReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<CostLines, List<CostLine>> _costLinesRefsTable(
    _$BaseRodaje db,
  ) => MultiTypedResultKey.fromTable(
    db.costLines,
    aliasName: 'expense_categories__code__cost_lines__category_code',
  );

  $CostLinesProcessedTableManager get costLinesRefs {
    final manager = $CostLinesTableManager($_db, $_db.costLines).filter(
      (f) => f.categoryCode.code.sqlEquals($_itemColumn<String>('code')!),
    );

    final cache = $_typedResult.readTableOrNull(_costLinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $ExpenseCategoriesFilterComposer
    extends Composer<_$BaseRodaje, ExpenseCategories> {
  $ExpenseCategoriesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get costGroup => $composableBuilder(
    column: $table.costGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isBuiltin => $composableBuilder(
    column: $table.isBuiltin,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> costLinesRefs(
    Expression<bool> Function($CostLinesFilterComposer f) f,
  ) {
    final $CostLinesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.costLines,
      getReferencedColumn: (t) => t.categoryCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CostLinesFilterComposer(
            $db: $db,
            $table: $db.costLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $ExpenseCategoriesOrderingComposer
    extends Composer<_$BaseRodaje, ExpenseCategories> {
  $ExpenseCategoriesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get costGroup => $composableBuilder(
    column: $table.costGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isBuiltin => $composableBuilder(
    column: $table.isBuiltin,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ExpenseCategoriesAnnotationComposer
    extends Composer<_$BaseRodaje, ExpenseCategories> {
  $ExpenseCategoriesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get costGroup =>
      $composableBuilder(column: $table.costGroup, builder: (column) => column);

  GeneratedColumn<int> get isBuiltin =>
      $composableBuilder(column: $table.isBuiltin, builder: (column) => column);

  Expression<T> costLinesRefs<T extends Object>(
    Expression<T> Function($CostLinesAnnotationComposer a) f,
  ) {
    final $CostLinesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.costLines,
      getReferencedColumn: (t) => t.categoryCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CostLinesAnnotationComposer(
            $db: $db,
            $table: $db.costLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $ExpenseCategoriesTableManager
    extends
        RootTableManager<
          _$BaseRodaje,
          ExpenseCategories,
          ExpenseCategory,
          $ExpenseCategoriesFilterComposer,
          $ExpenseCategoriesOrderingComposer,
          $ExpenseCategoriesAnnotationComposer,
          $ExpenseCategoriesCreateCompanionBuilder,
          $ExpenseCategoriesUpdateCompanionBuilder,
          (ExpenseCategory, $ExpenseCategoriesReferences),
          ExpenseCategory,
          PrefetchHooks Function({bool costLinesRefs})
        > {
  $ExpenseCategoriesTableManager(_$BaseRodaje db, ExpenseCategories table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ExpenseCategoriesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ExpenseCategoriesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ExpenseCategoriesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> costGroup = const Value.absent(),
                Value<int> isBuiltin = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpenseCategoriesCompanion(
                code: code,
                name: name,
                costGroup: costGroup,
                isBuiltin: isBuiltin,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String code,
                required String name,
                required String costGroup,
                Value<int> isBuiltin = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpenseCategoriesCompanion.insert(
                code: code,
                name: name,
                costGroup: costGroup,
                isBuiltin: isBuiltin,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<ExpenseCategories, ExpenseCategory>(table),
                  $ExpenseCategoriesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({costLinesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (costLinesRefs) db.costLines],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (costLinesRefs)
                    await $_getPrefetchedDataByColumns<
                      ExpenseCategory,
                      ExpenseCategories,
                      CostLine,
                      CostLines
                    >(
                      currentTable: table,
                      referencedTable: $ExpenseCategoriesReferences
                          ._costLinesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $ExpenseCategoriesReferences(
                            db,
                            table,
                            p0,
                          ).costLinesRefs,
                      currentColumn: 'code',
                      referencedColumn: 'category_code',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $ExpenseCategoriesProcessedTableManager =
    ProcessedTableManager<
      _$BaseRodaje,
      ExpenseCategories,
      ExpenseCategory,
      $ExpenseCategoriesFilterComposer,
      $ExpenseCategoriesOrderingComposer,
      $ExpenseCategoriesAnnotationComposer,
      $ExpenseCategoriesCreateCompanionBuilder,
      $ExpenseCategoriesUpdateCompanionBuilder,
      (ExpenseCategory, $ExpenseCategoriesReferences),
      ExpenseCategory,
      PrefetchHooks Function({bool costLinesRefs})
    >;
typedef $CostLinesCreateCompanionBuilder =
    CostLinesCompanion Function({
      required String id,
      required String entryId,
      required String categoryCode,
      Value<String?> description,
      required int amountMinor,
      Value<int> isRefund,
      Value<String> recurrence,
      Value<String?> accrualFrom,
      Value<String?> accrualTo,
      Value<int?> accrualDistanceM,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String hlc,
      required String deviceId,
      Value<int> rowid,
    });
typedef $CostLinesUpdateCompanionBuilder =
    CostLinesCompanion Function({
      Value<String> id,
      Value<String> entryId,
      Value<String> categoryCode,
      Value<String?> description,
      Value<int> amountMinor,
      Value<int> isRefund,
      Value<String> recurrence,
      Value<String?> accrualFrom,
      Value<String?> accrualTo,
      Value<int?> accrualDistanceM,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> hlc,
      Value<String> deviceId,
      Value<int> rowid,
    });

final class $CostLinesReferences
    extends BaseReferences<_$BaseRodaje, CostLines, CostLine> {
  $CostLinesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Entries _entryIdTable(_$BaseRodaje db) =>
      db.entries.createAlias('cost_lines__entry_id__entries__id');

  $EntriesProcessedTableManager get entryId {
    final $_column = $_itemColumn<String>('entry_id')!;

    final manager = $EntriesTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_entryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static ExpenseCategories _categoryCodeTable(_$BaseRodaje db) => db
      .expenseCategories
      .createAlias('cost_lines__category_code__expense_categories__code');

  $ExpenseCategoriesProcessedTableManager get categoryCode {
    final $_column = $_itemColumn<String>('category_code')!;

    final manager = $ExpenseCategoriesTableManager(
      $_db,
      $_db.expenseCategories,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<PartUsages, List<PartUsage>> _partUsagesRefsTable(
    _$BaseRodaje db,
  ) => MultiTypedResultKey.fromTable(
    db.partUsages,
    aliasName: 'cost_lines__id__part_usages__cost_line_id',
  );

  $PartUsagesProcessedTableManager get partUsagesRefs {
    final manager = $PartUsagesTableManager(
      $_db,
      $_db.partUsages,
    ).filter((f) => f.costLineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_partUsagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $CostLinesFilterComposer extends Composer<_$BaseRodaje, CostLines> {
  $CostLinesFilterComposer({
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

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isRefund => $composableBuilder(
    column: $table.isRefund,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recurrence => $composableBuilder(
    column: $table.recurrence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accrualFrom => $composableBuilder(
    column: $table.accrualFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accrualTo => $composableBuilder(
    column: $table.accrualTo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get accrualDistanceM => $composableBuilder(
    column: $table.accrualDistanceM,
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

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  $EntriesFilterComposer get entryId {
    final $EntriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $ExpenseCategoriesFilterComposer get categoryCode {
    final $ExpenseCategoriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryCode,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ExpenseCategoriesFilterComposer(
            $db: $db,
            $table: $db.expenseCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> partUsagesRefs(
    Expression<bool> Function($PartUsagesFilterComposer f) f,
  ) {
    final $PartUsagesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.partUsages,
      getReferencedColumn: (t) => t.costLineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PartUsagesFilterComposer(
            $db: $db,
            $table: $db.partUsages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $CostLinesOrderingComposer extends Composer<_$BaseRodaje, CostLines> {
  $CostLinesOrderingComposer({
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

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isRefund => $composableBuilder(
    column: $table.isRefund,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recurrence => $composableBuilder(
    column: $table.recurrence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accrualFrom => $composableBuilder(
    column: $table.accrualFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accrualTo => $composableBuilder(
    column: $table.accrualTo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get accrualDistanceM => $composableBuilder(
    column: $table.accrualDistanceM,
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

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  $EntriesOrderingComposer get entryId {
    final $EntriesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesOrderingComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $ExpenseCategoriesOrderingComposer get categoryCode {
    final $ExpenseCategoriesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryCode,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ExpenseCategoriesOrderingComposer(
            $db: $db,
            $table: $db.expenseCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CostLinesAnnotationComposer extends Composer<_$BaseRodaje, CostLines> {
  $CostLinesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get isRefund =>
      $composableBuilder(column: $table.isRefund, builder: (column) => column);

  GeneratedColumn<String> get recurrence => $composableBuilder(
    column: $table.recurrence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accrualFrom => $composableBuilder(
    column: $table.accrualFrom,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accrualTo =>
      $composableBuilder(column: $table.accrualTo, builder: (column) => column);

  GeneratedColumn<int> get accrualDistanceM => $composableBuilder(
    column: $table.accrualDistanceM,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get hlc =>
      $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  $EntriesAnnotationComposer get entryId {
    final $EntriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $ExpenseCategoriesAnnotationComposer get categoryCode {
    final $ExpenseCategoriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryCode,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ExpenseCategoriesAnnotationComposer(
            $db: $db,
            $table: $db.expenseCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> partUsagesRefs<T extends Object>(
    Expression<T> Function($PartUsagesAnnotationComposer a) f,
  ) {
    final $PartUsagesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.partUsages,
      getReferencedColumn: (t) => t.costLineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PartUsagesAnnotationComposer(
            $db: $db,
            $table: $db.partUsages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $CostLinesTableManager
    extends
        RootTableManager<
          _$BaseRodaje,
          CostLines,
          CostLine,
          $CostLinesFilterComposer,
          $CostLinesOrderingComposer,
          $CostLinesAnnotationComposer,
          $CostLinesCreateCompanionBuilder,
          $CostLinesUpdateCompanionBuilder,
          (CostLine, $CostLinesReferences),
          CostLine,
          PrefetchHooks Function({
            bool entryId,
            bool categoryCode,
            bool partUsagesRefs,
          })
        > {
  $CostLinesTableManager(_$BaseRodaje db, CostLines table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CostLinesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CostLinesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CostLinesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> entryId = const Value.absent(),
                Value<String> categoryCode = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<int> isRefund = const Value.absent(),
                Value<String> recurrence = const Value.absent(),
                Value<String?> accrualFrom = const Value.absent(),
                Value<String?> accrualTo = const Value.absent(),
                Value<int?> accrualDistanceM = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> hlc = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CostLinesCompanion(
                id: id,
                entryId: entryId,
                categoryCode: categoryCode,
                description: description,
                amountMinor: amountMinor,
                isRefund: isRefund,
                recurrence: recurrence,
                accrualFrom: accrualFrom,
                accrualTo: accrualTo,
                accrualDistanceM: accrualDistanceM,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String entryId,
                required String categoryCode,
                Value<String?> description = const Value.absent(),
                required int amountMinor,
                Value<int> isRefund = const Value.absent(),
                Value<String> recurrence = const Value.absent(),
                Value<String?> accrualFrom = const Value.absent(),
                Value<String?> accrualTo = const Value.absent(),
                Value<int?> accrualDistanceM = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String hlc,
                required String deviceId,
                Value<int> rowid = const Value.absent(),
              }) => CostLinesCompanion.insert(
                id: id,
                entryId: entryId,
                categoryCode: categoryCode,
                description: description,
                amountMinor: amountMinor,
                isRefund: isRefund,
                recurrence: recurrence,
                accrualFrom: accrualFrom,
                accrualTo: accrualTo,
                accrualDistanceM: accrualDistanceM,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<CostLines, CostLine>(table),
                  $CostLinesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                entryId = false,
                categoryCode = false,
                partUsagesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (partUsagesRefs) db.partUsages],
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
                        if (entryId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.entryId,
                                    referencedTable: $CostLinesReferences
                                        ._entryIdTable(db),
                                    referencedColumn: $CostLinesReferences
                                        ._entryIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (categoryCode) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.categoryCode,
                                    referencedTable: $CostLinesReferences
                                        ._categoryCodeTable(db),
                                    referencedColumn: $CostLinesReferences
                                        ._categoryCodeTable(db)
                                        .code,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (partUsagesRefs)
                        await $_getPrefetchedDataByColumns<
                          CostLine,
                          CostLines,
                          PartUsage,
                          PartUsages
                        >(
                          currentTable: table,
                          referencedTable: $CostLinesReferences
                              ._partUsagesRefsTable(db),
                          managerFromTypedResult: (p0) => $CostLinesReferences(
                            db,
                            table,
                            p0,
                          ).partUsagesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cost_line_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $CostLinesProcessedTableManager =
    ProcessedTableManager<
      _$BaseRodaje,
      CostLines,
      CostLine,
      $CostLinesFilterComposer,
      $CostLinesOrderingComposer,
      $CostLinesAnnotationComposer,
      $CostLinesCreateCompanionBuilder,
      $CostLinesUpdateCompanionBuilder,
      (CostLine, $CostLinesReferences),
      CostLine,
      PrefetchHooks Function({
        bool entryId,
        bool categoryCode,
        bool partUsagesRefs,
      })
    >;
typedef $PartUsagesCreateCompanionBuilder =
    PartUsagesCompanion Function({
      required String id,
      required String entryId,
      required String partKey,
      Value<String?> position,
      required String name,
      Value<String?> brand,
      Value<String?> reference,
      Value<double> quantity,
      Value<String> unit,
      Value<String?> costLineId,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String hlc,
      required String deviceId,
      Value<int> rowid,
    });
typedef $PartUsagesUpdateCompanionBuilder =
    PartUsagesCompanion Function({
      Value<String> id,
      Value<String> entryId,
      Value<String> partKey,
      Value<String?> position,
      Value<String> name,
      Value<String?> brand,
      Value<String?> reference,
      Value<double> quantity,
      Value<String> unit,
      Value<String?> costLineId,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> hlc,
      Value<String> deviceId,
      Value<int> rowid,
    });

final class $PartUsagesReferences
    extends BaseReferences<_$BaseRodaje, PartUsages, PartUsage> {
  $PartUsagesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Entries _entryIdTable(_$BaseRodaje db) =>
      db.entries.createAlias('part_usages__entry_id__entries__id');

  $EntriesProcessedTableManager get entryId {
    final $_column = $_itemColumn<String>('entry_id')!;

    final manager = $EntriesTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_entryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static CostLines _costLineIdTable(_$BaseRodaje db) =>
      db.costLines.createAlias('part_usages__cost_line_id__cost_lines__id');

  $CostLinesProcessedTableManager? get costLineId {
    final $_column = $_itemColumn<String>('cost_line_id');
    if ($_column == null) return null;
    final manager = $CostLinesTableManager(
      $_db,
      $_db.costLines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_costLineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $PartUsagesFilterComposer extends Composer<_$BaseRodaje, PartUsages> {
  $PartUsagesFilterComposer({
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

  ColumnFilters<String> get partKey => $composableBuilder(
    column: $table.partKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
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

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  $EntriesFilterComposer get entryId {
    final $EntriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $CostLinesFilterComposer get costLineId {
    final $CostLinesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.costLineId,
      referencedTable: $db.costLines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CostLinesFilterComposer(
            $db: $db,
            $table: $db.costLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PartUsagesOrderingComposer extends Composer<_$BaseRodaje, PartUsages> {
  $PartUsagesOrderingComposer({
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

  ColumnOrderings<String> get partKey => $composableBuilder(
    column: $table.partKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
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

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  $EntriesOrderingComposer get entryId {
    final $EntriesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesOrderingComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $CostLinesOrderingComposer get costLineId {
    final $CostLinesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.costLineId,
      referencedTable: $db.costLines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CostLinesOrderingComposer(
            $db: $db,
            $table: $db.costLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PartUsagesAnnotationComposer extends Composer<_$BaseRodaje, PartUsages> {
  $PartUsagesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get partKey =>
      $composableBuilder(column: $table.partKey, builder: (column) => column);

  GeneratedColumn<String> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get hlc =>
      $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  $EntriesAnnotationComposer get entryId {
    final $EntriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $CostLinesAnnotationComposer get costLineId {
    final $CostLinesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.costLineId,
      referencedTable: $db.costLines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CostLinesAnnotationComposer(
            $db: $db,
            $table: $db.costLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PartUsagesTableManager
    extends
        RootTableManager<
          _$BaseRodaje,
          PartUsages,
          PartUsage,
          $PartUsagesFilterComposer,
          $PartUsagesOrderingComposer,
          $PartUsagesAnnotationComposer,
          $PartUsagesCreateCompanionBuilder,
          $PartUsagesUpdateCompanionBuilder,
          (PartUsage, $PartUsagesReferences),
          PartUsage,
          PrefetchHooks Function({bool entryId, bool costLineId})
        > {
  $PartUsagesTableManager(_$BaseRodaje db, PartUsages table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PartUsagesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PartUsagesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PartUsagesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> entryId = const Value.absent(),
                Value<String> partKey = const Value.absent(),
                Value<String?> position = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> brand = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<String?> costLineId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> hlc = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PartUsagesCompanion(
                id: id,
                entryId: entryId,
                partKey: partKey,
                position: position,
                name: name,
                brand: brand,
                reference: reference,
                quantity: quantity,
                unit: unit,
                costLineId: costLineId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String entryId,
                required String partKey,
                Value<String?> position = const Value.absent(),
                required String name,
                Value<String?> brand = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<String?> costLineId = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String hlc,
                required String deviceId,
                Value<int> rowid = const Value.absent(),
              }) => PartUsagesCompanion.insert(
                id: id,
                entryId: entryId,
                partKey: partKey,
                position: position,
                name: name,
                brand: brand,
                reference: reference,
                quantity: quantity,
                unit: unit,
                costLineId: costLineId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PartUsages, PartUsage>(table),
                  $PartUsagesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({entryId = false, costLineId = false}) {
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
                    if (entryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.entryId,
                                referencedTable: $PartUsagesReferences
                                    ._entryIdTable(db),
                                referencedColumn: $PartUsagesReferences
                                    ._entryIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (costLineId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.costLineId,
                                referencedTable: $PartUsagesReferences
                                    ._costLineIdTable(db),
                                referencedColumn: $PartUsagesReferences
                                    ._costLineIdTable(db)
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

typedef $PartUsagesProcessedTableManager =
    ProcessedTableManager<
      _$BaseRodaje,
      PartUsages,
      PartUsage,
      $PartUsagesFilterComposer,
      $PartUsagesOrderingComposer,
      $PartUsagesAnnotationComposer,
      $PartUsagesCreateCompanionBuilder,
      $PartUsagesUpdateCompanionBuilder,
      (PartUsage, $PartUsagesReferences),
      PartUsage,
      PrefetchHooks Function({bool entryId, bool costLineId})
    >;
typedef $MaintenancePlansCreateCompanionBuilder =
    MaintenancePlansCompanion Function({
      required String id,
      required String vehicleId,
      required String procedureId,
      Value<int?> intervalM,
      Value<int?> intervalTimeN,
      Value<String?> intervalTimeUnit,
      Value<String> combine,
      Value<int> leadM,
      Value<int> leadDays,
      Value<String?> baselineOn,
      Value<int?> baselineTotalM,
      required String sourceKind,
      Value<String?> sourceRef,
      Value<int> isActive,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String hlc,
      required String deviceId,
      Value<int> rowid,
    });
typedef $MaintenancePlansUpdateCompanionBuilder =
    MaintenancePlansCompanion Function({
      Value<String> id,
      Value<String> vehicleId,
      Value<String> procedureId,
      Value<int?> intervalM,
      Value<int?> intervalTimeN,
      Value<String?> intervalTimeUnit,
      Value<String> combine,
      Value<int> leadM,
      Value<int> leadDays,
      Value<String?> baselineOn,
      Value<int?> baselineTotalM,
      Value<String> sourceKind,
      Value<String?> sourceRef,
      Value<int> isActive,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> hlc,
      Value<String> deviceId,
      Value<int> rowid,
    });

final class $MaintenancePlansReferences
    extends BaseReferences<_$BaseRodaje, MaintenancePlans, MaintenancePlan> {
  $MaintenancePlansReferences(super.$_db, super.$_table, super.$_typedResult);

  static Vehicles _vehicleIdTable(_$BaseRodaje db) =>
      db.vehicles.createAlias('maintenance_plans__vehicle_id__vehicles__id');

  $VehiclesProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<String>('vehicle_id')!;

    final manager = $VehiclesTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Procedures _procedureIdTable(_$BaseRodaje db) => db.procedures
      .createAlias('maintenance_plans__procedure_id__procedures__id');

  $ProceduresProcessedTableManager get procedureId {
    final $_column = $_itemColumn<String>('procedure_id')!;

    final manager = $ProceduresTableManager(
      $_db,
      $_db.procedures,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_procedureIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $MaintenancePlansFilterComposer
    extends Composer<_$BaseRodaje, MaintenancePlans> {
  $MaintenancePlansFilterComposer({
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

  ColumnFilters<int> get intervalM => $composableBuilder(
    column: $table.intervalM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalTimeN => $composableBuilder(
    column: $table.intervalTimeN,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get intervalTimeUnit => $composableBuilder(
    column: $table.intervalTimeUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get combine => $composableBuilder(
    column: $table.combine,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get leadM => $composableBuilder(
    column: $table.leadM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get leadDays => $composableBuilder(
    column: $table.leadDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baselineOn => $composableBuilder(
    column: $table.baselineOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get baselineTotalM => $composableBuilder(
    column: $table.baselineTotalM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceKind => $composableBuilder(
    column: $table.sourceKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceRef => $composableBuilder(
    column: $table.sourceRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isActive => $composableBuilder(
    column: $table.isActive,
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

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  $VehiclesFilterComposer get vehicleId {
    final $VehiclesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $VehiclesFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $ProceduresFilterComposer get procedureId {
    final $ProceduresFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.procedureId,
      referencedTable: $db.procedures,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProceduresFilterComposer(
            $db: $db,
            $table: $db.procedures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MaintenancePlansOrderingComposer
    extends Composer<_$BaseRodaje, MaintenancePlans> {
  $MaintenancePlansOrderingComposer({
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

  ColumnOrderings<int> get intervalM => $composableBuilder(
    column: $table.intervalM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalTimeN => $composableBuilder(
    column: $table.intervalTimeN,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get intervalTimeUnit => $composableBuilder(
    column: $table.intervalTimeUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get combine => $composableBuilder(
    column: $table.combine,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get leadM => $composableBuilder(
    column: $table.leadM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get leadDays => $composableBuilder(
    column: $table.leadDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baselineOn => $composableBuilder(
    column: $table.baselineOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get baselineTotalM => $composableBuilder(
    column: $table.baselineTotalM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceKind => $composableBuilder(
    column: $table.sourceKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceRef => $composableBuilder(
    column: $table.sourceRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isActive => $composableBuilder(
    column: $table.isActive,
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

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  $VehiclesOrderingComposer get vehicleId {
    final $VehiclesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $VehiclesOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $ProceduresOrderingComposer get procedureId {
    final $ProceduresOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.procedureId,
      referencedTable: $db.procedures,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProceduresOrderingComposer(
            $db: $db,
            $table: $db.procedures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MaintenancePlansAnnotationComposer
    extends Composer<_$BaseRodaje, MaintenancePlans> {
  $MaintenancePlansAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get intervalM =>
      $composableBuilder(column: $table.intervalM, builder: (column) => column);

  GeneratedColumn<int> get intervalTimeN => $composableBuilder(
    column: $table.intervalTimeN,
    builder: (column) => column,
  );

  GeneratedColumn<String> get intervalTimeUnit => $composableBuilder(
    column: $table.intervalTimeUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get combine =>
      $composableBuilder(column: $table.combine, builder: (column) => column);

  GeneratedColumn<int> get leadM =>
      $composableBuilder(column: $table.leadM, builder: (column) => column);

  GeneratedColumn<int> get leadDays =>
      $composableBuilder(column: $table.leadDays, builder: (column) => column);

  GeneratedColumn<String> get baselineOn => $composableBuilder(
    column: $table.baselineOn,
    builder: (column) => column,
  );

  GeneratedColumn<int> get baselineTotalM => $composableBuilder(
    column: $table.baselineTotalM,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceKind => $composableBuilder(
    column: $table.sourceKind,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceRef =>
      $composableBuilder(column: $table.sourceRef, builder: (column) => column);

  GeneratedColumn<int> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get hlc =>
      $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  $VehiclesAnnotationComposer get vehicleId {
    final $VehiclesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $VehiclesAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $ProceduresAnnotationComposer get procedureId {
    final $ProceduresAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.procedureId,
      referencedTable: $db.procedures,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProceduresAnnotationComposer(
            $db: $db,
            $table: $db.procedures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MaintenancePlansTableManager
    extends
        RootTableManager<
          _$BaseRodaje,
          MaintenancePlans,
          MaintenancePlan,
          $MaintenancePlansFilterComposer,
          $MaintenancePlansOrderingComposer,
          $MaintenancePlansAnnotationComposer,
          $MaintenancePlansCreateCompanionBuilder,
          $MaintenancePlansUpdateCompanionBuilder,
          (MaintenancePlan, $MaintenancePlansReferences),
          MaintenancePlan,
          PrefetchHooks Function({bool vehicleId, bool procedureId})
        > {
  $MaintenancePlansTableManager(_$BaseRodaje db, MaintenancePlans table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $MaintenancePlansFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $MaintenancePlansOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $MaintenancePlansAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String> procedureId = const Value.absent(),
                Value<int?> intervalM = const Value.absent(),
                Value<int?> intervalTimeN = const Value.absent(),
                Value<String?> intervalTimeUnit = const Value.absent(),
                Value<String> combine = const Value.absent(),
                Value<int> leadM = const Value.absent(),
                Value<int> leadDays = const Value.absent(),
                Value<String?> baselineOn = const Value.absent(),
                Value<int?> baselineTotalM = const Value.absent(),
                Value<String> sourceKind = const Value.absent(),
                Value<String?> sourceRef = const Value.absent(),
                Value<int> isActive = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> hlc = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MaintenancePlansCompanion(
                id: id,
                vehicleId: vehicleId,
                procedureId: procedureId,
                intervalM: intervalM,
                intervalTimeN: intervalTimeN,
                intervalTimeUnit: intervalTimeUnit,
                combine: combine,
                leadM: leadM,
                leadDays: leadDays,
                baselineOn: baselineOn,
                baselineTotalM: baselineTotalM,
                sourceKind: sourceKind,
                sourceRef: sourceRef,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String vehicleId,
                required String procedureId,
                Value<int?> intervalM = const Value.absent(),
                Value<int?> intervalTimeN = const Value.absent(),
                Value<String?> intervalTimeUnit = const Value.absent(),
                Value<String> combine = const Value.absent(),
                Value<int> leadM = const Value.absent(),
                Value<int> leadDays = const Value.absent(),
                Value<String?> baselineOn = const Value.absent(),
                Value<int?> baselineTotalM = const Value.absent(),
                required String sourceKind,
                Value<String?> sourceRef = const Value.absent(),
                Value<int> isActive = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String hlc,
                required String deviceId,
                Value<int> rowid = const Value.absent(),
              }) => MaintenancePlansCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                procedureId: procedureId,
                intervalM: intervalM,
                intervalTimeN: intervalTimeN,
                intervalTimeUnit: intervalTimeUnit,
                combine: combine,
                leadM: leadM,
                leadDays: leadDays,
                baselineOn: baselineOn,
                baselineTotalM: baselineTotalM,
                sourceKind: sourceKind,
                sourceRef: sourceRef,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<MaintenancePlans, MaintenancePlan>(table),
                  $MaintenancePlansReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false, procedureId = false}) {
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
                    if (vehicleId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.vehicleId,
                                referencedTable: $MaintenancePlansReferences
                                    ._vehicleIdTable(db),
                                referencedColumn: $MaintenancePlansReferences
                                    ._vehicleIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (procedureId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.procedureId,
                                referencedTable: $MaintenancePlansReferences
                                    ._procedureIdTable(db),
                                referencedColumn: $MaintenancePlansReferences
                                    ._procedureIdTable(db)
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

typedef $MaintenancePlansProcessedTableManager =
    ProcessedTableManager<
      _$BaseRodaje,
      MaintenancePlans,
      MaintenancePlan,
      $MaintenancePlansFilterComposer,
      $MaintenancePlansOrderingComposer,
      $MaintenancePlansAnnotationComposer,
      $MaintenancePlansCreateCompanionBuilder,
      $MaintenancePlansUpdateCompanionBuilder,
      (MaintenancePlan, $MaintenancePlansReferences),
      MaintenancePlan,
      PrefetchHooks Function({bool vehicleId, bool procedureId})
    >;
typedef $FuelFillsCreateCompanionBuilder =
    FuelFillsCompanion Function({
      required String entryId,
      required String fillKind,
      required int volumeMl,
      Value<int?> unitPriceMinor,
      required String enteredUnit,
      Value<String?> derivedField,
      Value<int> missedBefore,
      Value<int?> levelAfterPct,
      Value<String?> fuelGrade,
      Value<int> rowid,
    });
typedef $FuelFillsUpdateCompanionBuilder =
    FuelFillsCompanion Function({
      Value<String> entryId,
      Value<String> fillKind,
      Value<int> volumeMl,
      Value<int?> unitPriceMinor,
      Value<String> enteredUnit,
      Value<String?> derivedField,
      Value<int> missedBefore,
      Value<int?> levelAfterPct,
      Value<String?> fuelGrade,
      Value<int> rowid,
    });

final class $FuelFillsReferences
    extends BaseReferences<_$BaseRodaje, FuelFills, FuelFill> {
  $FuelFillsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Entries _entryIdTable(_$BaseRodaje db) =>
      db.entries.createAlias('fuel_fills__entry_id__entries__id');

  $EntriesProcessedTableManager get entryId {
    final $_column = $_itemColumn<String>('entry_id')!;

    final manager = $EntriesTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_entryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $FuelFillsFilterComposer extends Composer<_$BaseRodaje, FuelFills> {
  $FuelFillsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get fillKind => $composableBuilder(
    column: $table.fillKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get volumeMl => $composableBuilder(
    column: $table.volumeMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitPriceMinor => $composableBuilder(
    column: $table.unitPriceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get enteredUnit => $composableBuilder(
    column: $table.enteredUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get derivedField => $composableBuilder(
    column: $table.derivedField,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get missedBefore => $composableBuilder(
    column: $table.missedBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get levelAfterPct => $composableBuilder(
    column: $table.levelAfterPct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fuelGrade => $composableBuilder(
    column: $table.fuelGrade,
    builder: (column) => ColumnFilters(column),
  );

  $EntriesFilterComposer get entryId {
    final $EntriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $FuelFillsOrderingComposer extends Composer<_$BaseRodaje, FuelFills> {
  $FuelFillsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get fillKind => $composableBuilder(
    column: $table.fillKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get volumeMl => $composableBuilder(
    column: $table.volumeMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitPriceMinor => $composableBuilder(
    column: $table.unitPriceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get enteredUnit => $composableBuilder(
    column: $table.enteredUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get derivedField => $composableBuilder(
    column: $table.derivedField,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get missedBefore => $composableBuilder(
    column: $table.missedBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get levelAfterPct => $composableBuilder(
    column: $table.levelAfterPct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fuelGrade => $composableBuilder(
    column: $table.fuelGrade,
    builder: (column) => ColumnOrderings(column),
  );

  $EntriesOrderingComposer get entryId {
    final $EntriesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesOrderingComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $FuelFillsAnnotationComposer extends Composer<_$BaseRodaje, FuelFills> {
  $FuelFillsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get fillKind =>
      $composableBuilder(column: $table.fillKind, builder: (column) => column);

  GeneratedColumn<int> get volumeMl =>
      $composableBuilder(column: $table.volumeMl, builder: (column) => column);

  GeneratedColumn<int> get unitPriceMinor => $composableBuilder(
    column: $table.unitPriceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get enteredUnit => $composableBuilder(
    column: $table.enteredUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get derivedField => $composableBuilder(
    column: $table.derivedField,
    builder: (column) => column,
  );

  GeneratedColumn<int> get missedBefore => $composableBuilder(
    column: $table.missedBefore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get levelAfterPct => $composableBuilder(
    column: $table.levelAfterPct,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fuelGrade =>
      $composableBuilder(column: $table.fuelGrade, builder: (column) => column);

  $EntriesAnnotationComposer get entryId {
    final $EntriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $FuelFillsTableManager
    extends
        RootTableManager<
          _$BaseRodaje,
          FuelFills,
          FuelFill,
          $FuelFillsFilterComposer,
          $FuelFillsOrderingComposer,
          $FuelFillsAnnotationComposer,
          $FuelFillsCreateCompanionBuilder,
          $FuelFillsUpdateCompanionBuilder,
          (FuelFill, $FuelFillsReferences),
          FuelFill,
          PrefetchHooks Function({bool entryId})
        > {
  $FuelFillsTableManager(_$BaseRodaje db, FuelFills table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $FuelFillsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $FuelFillsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $FuelFillsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> entryId = const Value.absent(),
                Value<String> fillKind = const Value.absent(),
                Value<int> volumeMl = const Value.absent(),
                Value<int?> unitPriceMinor = const Value.absent(),
                Value<String> enteredUnit = const Value.absent(),
                Value<String?> derivedField = const Value.absent(),
                Value<int> missedBefore = const Value.absent(),
                Value<int?> levelAfterPct = const Value.absent(),
                Value<String?> fuelGrade = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FuelFillsCompanion(
                entryId: entryId,
                fillKind: fillKind,
                volumeMl: volumeMl,
                unitPriceMinor: unitPriceMinor,
                enteredUnit: enteredUnit,
                derivedField: derivedField,
                missedBefore: missedBefore,
                levelAfterPct: levelAfterPct,
                fuelGrade: fuelGrade,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String entryId,
                required String fillKind,
                required int volumeMl,
                Value<int?> unitPriceMinor = const Value.absent(),
                required String enteredUnit,
                Value<String?> derivedField = const Value.absent(),
                Value<int> missedBefore = const Value.absent(),
                Value<int?> levelAfterPct = const Value.absent(),
                Value<String?> fuelGrade = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FuelFillsCompanion.insert(
                entryId: entryId,
                fillKind: fillKind,
                volumeMl: volumeMl,
                unitPriceMinor: unitPriceMinor,
                enteredUnit: enteredUnit,
                derivedField: derivedField,
                missedBefore: missedBefore,
                levelAfterPct: levelAfterPct,
                fuelGrade: fuelGrade,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<FuelFills, FuelFill>(table),
                  $FuelFillsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({entryId = false}) {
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
                    if (entryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.entryId,
                                referencedTable: $FuelFillsReferences
                                    ._entryIdTable(db),
                                referencedColumn: $FuelFillsReferences
                                    ._entryIdTable(db)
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

typedef $FuelFillsProcessedTableManager =
    ProcessedTableManager<
      _$BaseRodaje,
      FuelFills,
      FuelFill,
      $FuelFillsFilterComposer,
      $FuelFillsOrderingComposer,
      $FuelFillsAnnotationComposer,
      $FuelFillsCreateCompanionBuilder,
      $FuelFillsUpdateCompanionBuilder,
      (FuelFill, $FuelFillsReferences),
      FuelFill,
      PrefetchHooks Function({bool entryId})
    >;
typedef $MaintenanceDetailsCreateCompanionBuilder =
    MaintenanceDetailsCompanion Function({
      required String entryId,
      required String kind,
      Value<String?> mechanic,
      Value<String?> description,
      Value<int> rowid,
    });
typedef $MaintenanceDetailsUpdateCompanionBuilder =
    MaintenanceDetailsCompanion Function({
      Value<String> entryId,
      Value<String> kind,
      Value<String?> mechanic,
      Value<String?> description,
      Value<int> rowid,
    });

final class $MaintenanceDetailsReferences
    extends
        BaseReferences<_$BaseRodaje, MaintenanceDetails, MaintenanceDetail> {
  $MaintenanceDetailsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Entries _entryIdTable(_$BaseRodaje db) =>
      db.entries.createAlias('maintenance_details__entry_id__entries__id');

  $EntriesProcessedTableManager get entryId {
    final $_column = $_itemColumn<String>('entry_id')!;

    final manager = $EntriesTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_entryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $MaintenanceDetailsFilterComposer
    extends Composer<_$BaseRodaje, MaintenanceDetails> {
  $MaintenanceDetailsFilterComposer({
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

  ColumnFilters<String> get mechanic => $composableBuilder(
    column: $table.mechanic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  $EntriesFilterComposer get entryId {
    final $EntriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MaintenanceDetailsOrderingComposer
    extends Composer<_$BaseRodaje, MaintenanceDetails> {
  $MaintenanceDetailsOrderingComposer({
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

  ColumnOrderings<String> get mechanic => $composableBuilder(
    column: $table.mechanic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  $EntriesOrderingComposer get entryId {
    final $EntriesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesOrderingComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MaintenanceDetailsAnnotationComposer
    extends Composer<_$BaseRodaje, MaintenanceDetails> {
  $MaintenanceDetailsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get mechanic =>
      $composableBuilder(column: $table.mechanic, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  $EntriesAnnotationComposer get entryId {
    final $EntriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MaintenanceDetailsTableManager
    extends
        RootTableManager<
          _$BaseRodaje,
          MaintenanceDetails,
          MaintenanceDetail,
          $MaintenanceDetailsFilterComposer,
          $MaintenanceDetailsOrderingComposer,
          $MaintenanceDetailsAnnotationComposer,
          $MaintenanceDetailsCreateCompanionBuilder,
          $MaintenanceDetailsUpdateCompanionBuilder,
          (MaintenanceDetail, $MaintenanceDetailsReferences),
          MaintenanceDetail,
          PrefetchHooks Function({bool entryId})
        > {
  $MaintenanceDetailsTableManager(_$BaseRodaje db, MaintenanceDetails table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $MaintenanceDetailsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $MaintenanceDetailsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $MaintenanceDetailsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> entryId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> mechanic = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MaintenanceDetailsCompanion(
                entryId: entryId,
                kind: kind,
                mechanic: mechanic,
                description: description,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String entryId,
                required String kind,
                Value<String?> mechanic = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MaintenanceDetailsCompanion.insert(
                entryId: entryId,
                kind: kind,
                mechanic: mechanic,
                description: description,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<MaintenanceDetails, MaintenanceDetail>(table),
                  $MaintenanceDetailsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({entryId = false}) {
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
                    if (entryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.entryId,
                                referencedTable: $MaintenanceDetailsReferences
                                    ._entryIdTable(db),
                                referencedColumn: $MaintenanceDetailsReferences
                                    ._entryIdTable(db)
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

typedef $MaintenanceDetailsProcessedTableManager =
    ProcessedTableManager<
      _$BaseRodaje,
      MaintenanceDetails,
      MaintenanceDetail,
      $MaintenanceDetailsFilterComposer,
      $MaintenanceDetailsOrderingComposer,
      $MaintenanceDetailsAnnotationComposer,
      $MaintenanceDetailsCreateCompanionBuilder,
      $MaintenanceDetailsUpdateCompanionBuilder,
      (MaintenanceDetail, $MaintenanceDetailsReferences),
      MaintenanceDetail,
      PrefetchHooks Function({bool entryId})
    >;
typedef $AdditiveDetailsCreateCompanionBuilder =
    AdditiveDetailsCompanion Function({
      required String entryId,
      required String product,
      required String appliedTo,
      Value<int?> quantityMl,
      Value<int> rowid,
    });
typedef $AdditiveDetailsUpdateCompanionBuilder =
    AdditiveDetailsCompanion Function({
      Value<String> entryId,
      Value<String> product,
      Value<String> appliedTo,
      Value<int?> quantityMl,
      Value<int> rowid,
    });

final class $AdditiveDetailsReferences
    extends BaseReferences<_$BaseRodaje, AdditiveDetails, AdditiveDetail> {
  $AdditiveDetailsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Entries _entryIdTable(_$BaseRodaje db) =>
      db.entries.createAlias('additive_details__entry_id__entries__id');

  $EntriesProcessedTableManager get entryId {
    final $_column = $_itemColumn<String>('entry_id')!;

    final manager = $EntriesTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_entryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $AdditiveDetailsFilterComposer
    extends Composer<_$BaseRodaje, AdditiveDetails> {
  $AdditiveDetailsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get product => $composableBuilder(
    column: $table.product,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appliedTo => $composableBuilder(
    column: $table.appliedTo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantityMl => $composableBuilder(
    column: $table.quantityMl,
    builder: (column) => ColumnFilters(column),
  );

  $EntriesFilterComposer get entryId {
    final $EntriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AdditiveDetailsOrderingComposer
    extends Composer<_$BaseRodaje, AdditiveDetails> {
  $AdditiveDetailsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get product => $composableBuilder(
    column: $table.product,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appliedTo => $composableBuilder(
    column: $table.appliedTo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantityMl => $composableBuilder(
    column: $table.quantityMl,
    builder: (column) => ColumnOrderings(column),
  );

  $EntriesOrderingComposer get entryId {
    final $EntriesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesOrderingComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AdditiveDetailsAnnotationComposer
    extends Composer<_$BaseRodaje, AdditiveDetails> {
  $AdditiveDetailsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get product =>
      $composableBuilder(column: $table.product, builder: (column) => column);

  GeneratedColumn<String> get appliedTo =>
      $composableBuilder(column: $table.appliedTo, builder: (column) => column);

  GeneratedColumn<int> get quantityMl => $composableBuilder(
    column: $table.quantityMl,
    builder: (column) => column,
  );

  $EntriesAnnotationComposer get entryId {
    final $EntriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AdditiveDetailsTableManager
    extends
        RootTableManager<
          _$BaseRodaje,
          AdditiveDetails,
          AdditiveDetail,
          $AdditiveDetailsFilterComposer,
          $AdditiveDetailsOrderingComposer,
          $AdditiveDetailsAnnotationComposer,
          $AdditiveDetailsCreateCompanionBuilder,
          $AdditiveDetailsUpdateCompanionBuilder,
          (AdditiveDetail, $AdditiveDetailsReferences),
          AdditiveDetail,
          PrefetchHooks Function({bool entryId})
        > {
  $AdditiveDetailsTableManager(_$BaseRodaje db, AdditiveDetails table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AdditiveDetailsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AdditiveDetailsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AdditiveDetailsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> entryId = const Value.absent(),
                Value<String> product = const Value.absent(),
                Value<String> appliedTo = const Value.absent(),
                Value<int?> quantityMl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AdditiveDetailsCompanion(
                entryId: entryId,
                product: product,
                appliedTo: appliedTo,
                quantityMl: quantityMl,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String entryId,
                required String product,
                required String appliedTo,
                Value<int?> quantityMl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AdditiveDetailsCompanion.insert(
                entryId: entryId,
                product: product,
                appliedTo: appliedTo,
                quantityMl: quantityMl,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AdditiveDetails, AdditiveDetail>(table),
                  $AdditiveDetailsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({entryId = false}) {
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
                    if (entryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.entryId,
                                referencedTable: $AdditiveDetailsReferences
                                    ._entryIdTable(db),
                                referencedColumn: $AdditiveDetailsReferences
                                    ._entryIdTable(db)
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

typedef $AdditiveDetailsProcessedTableManager =
    ProcessedTableManager<
      _$BaseRodaje,
      AdditiveDetails,
      AdditiveDetail,
      $AdditiveDetailsFilterComposer,
      $AdditiveDetailsOrderingComposer,
      $AdditiveDetailsAnnotationComposer,
      $AdditiveDetailsCreateCompanionBuilder,
      $AdditiveDetailsUpdateCompanionBuilder,
      (AdditiveDetail, $AdditiveDetailsReferences),
      AdditiveDetail,
      PrefetchHooks Function({bool entryId})
    >;
typedef $WashDetailsCreateCompanionBuilder =
    WashDetailsCompanion Function({
      required String entryId,
      required String washType,
      Value<int> rowid,
    });
typedef $WashDetailsUpdateCompanionBuilder =
    WashDetailsCompanion Function({
      Value<String> entryId,
      Value<String> washType,
      Value<int> rowid,
    });

final class $WashDetailsReferences
    extends BaseReferences<_$BaseRodaje, WashDetails, WashDetail> {
  $WashDetailsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Entries _entryIdTable(_$BaseRodaje db) =>
      db.entries.createAlias('wash_details__entry_id__entries__id');

  $EntriesProcessedTableManager get entryId {
    final $_column = $_itemColumn<String>('entry_id')!;

    final manager = $EntriesTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_entryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $WashDetailsFilterComposer extends Composer<_$BaseRodaje, WashDetails> {
  $WashDetailsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get washType => $composableBuilder(
    column: $table.washType,
    builder: (column) => ColumnFilters(column),
  );

  $EntriesFilterComposer get entryId {
    final $EntriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $WashDetailsOrderingComposer extends Composer<_$BaseRodaje, WashDetails> {
  $WashDetailsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get washType => $composableBuilder(
    column: $table.washType,
    builder: (column) => ColumnOrderings(column),
  );

  $EntriesOrderingComposer get entryId {
    final $EntriesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesOrderingComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $WashDetailsAnnotationComposer
    extends Composer<_$BaseRodaje, WashDetails> {
  $WashDetailsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get washType =>
      $composableBuilder(column: $table.washType, builder: (column) => column);

  $EntriesAnnotationComposer get entryId {
    final $EntriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $WashDetailsTableManager
    extends
        RootTableManager<
          _$BaseRodaje,
          WashDetails,
          WashDetail,
          $WashDetailsFilterComposer,
          $WashDetailsOrderingComposer,
          $WashDetailsAnnotationComposer,
          $WashDetailsCreateCompanionBuilder,
          $WashDetailsUpdateCompanionBuilder,
          (WashDetail, $WashDetailsReferences),
          WashDetail,
          PrefetchHooks Function({bool entryId})
        > {
  $WashDetailsTableManager(_$BaseRodaje db, WashDetails table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $WashDetailsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $WashDetailsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $WashDetailsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> entryId = const Value.absent(),
                Value<String> washType = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WashDetailsCompanion(
                entryId: entryId,
                washType: washType,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String entryId,
                required String washType,
                Value<int> rowid = const Value.absent(),
              }) => WashDetailsCompanion.insert(
                entryId: entryId,
                washType: washType,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<WashDetails, WashDetail>(table),
                  $WashDetailsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({entryId = false}) {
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
                    if (entryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.entryId,
                                referencedTable: $WashDetailsReferences
                                    ._entryIdTable(db),
                                referencedColumn: $WashDetailsReferences
                                    ._entryIdTable(db)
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

typedef $WashDetailsProcessedTableManager =
    ProcessedTableManager<
      _$BaseRodaje,
      WashDetails,
      WashDetail,
      $WashDetailsFilterComposer,
      $WashDetailsOrderingComposer,
      $WashDetailsAnnotationComposer,
      $WashDetailsCreateCompanionBuilder,
      $WashDetailsUpdateCompanionBuilder,
      (WashDetail, $WashDetailsReferences),
      WashDetail,
      PrefetchHooks Function({bool entryId})
    >;
typedef $IncidentDetailsCreateCompanionBuilder =
    IncidentDetailsCompanion Function({
      required String entryId,
      required String symptom,
      Value<String?> componentKey,
      required String severity,
      Value<String?> resolvedByEntryId,
      Value<int> rowid,
    });
typedef $IncidentDetailsUpdateCompanionBuilder =
    IncidentDetailsCompanion Function({
      Value<String> entryId,
      Value<String> symptom,
      Value<String?> componentKey,
      Value<String> severity,
      Value<String?> resolvedByEntryId,
      Value<int> rowid,
    });

final class $IncidentDetailsReferences
    extends BaseReferences<_$BaseRodaje, IncidentDetails, IncidentDetail> {
  $IncidentDetailsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Entries _entryIdTable(_$BaseRodaje db) =>
      db.entries.createAlias('incident_details__entry_id__entries__id');

  $EntriesProcessedTableManager get entryId {
    final $_column = $_itemColumn<String>('entry_id')!;

    final manager = $EntriesTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_entryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Entries _resolvedByEntryIdTable(_$BaseRodaje db) => db.entries
      .createAlias('incident_details__resolved_by_entry_id__entries__id');

  $EntriesProcessedTableManager? get resolvedByEntryId {
    final $_column = $_itemColumn<String>('resolved_by_entry_id');
    if ($_column == null) return null;
    final manager = $EntriesTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_resolvedByEntryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $IncidentDetailsFilterComposer
    extends Composer<_$BaseRodaje, IncidentDetails> {
  $IncidentDetailsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get symptom => $composableBuilder(
    column: $table.symptom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get componentKey => $composableBuilder(
    column: $table.componentKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnFilters(column),
  );

  $EntriesFilterComposer get entryId {
    final $EntriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $EntriesFilterComposer get resolvedByEntryId {
    final $EntriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resolvedByEntryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $IncidentDetailsOrderingComposer
    extends Composer<_$BaseRodaje, IncidentDetails> {
  $IncidentDetailsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get symptom => $composableBuilder(
    column: $table.symptom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get componentKey => $composableBuilder(
    column: $table.componentKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnOrderings(column),
  );

  $EntriesOrderingComposer get entryId {
    final $EntriesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesOrderingComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $EntriesOrderingComposer get resolvedByEntryId {
    final $EntriesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resolvedByEntryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesOrderingComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $IncidentDetailsAnnotationComposer
    extends Composer<_$BaseRodaje, IncidentDetails> {
  $IncidentDetailsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get symptom =>
      $composableBuilder(column: $table.symptom, builder: (column) => column);

  GeneratedColumn<String> get componentKey => $composableBuilder(
    column: $table.componentKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get severity =>
      $composableBuilder(column: $table.severity, builder: (column) => column);

  $EntriesAnnotationComposer get entryId {
    final $EntriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $EntriesAnnotationComposer get resolvedByEntryId {
    final $EntriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resolvedByEntryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EntriesAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $IncidentDetailsTableManager
    extends
        RootTableManager<
          _$BaseRodaje,
          IncidentDetails,
          IncidentDetail,
          $IncidentDetailsFilterComposer,
          $IncidentDetailsOrderingComposer,
          $IncidentDetailsAnnotationComposer,
          $IncidentDetailsCreateCompanionBuilder,
          $IncidentDetailsUpdateCompanionBuilder,
          (IncidentDetail, $IncidentDetailsReferences),
          IncidentDetail,
          PrefetchHooks Function({bool entryId, bool resolvedByEntryId})
        > {
  $IncidentDetailsTableManager(_$BaseRodaje db, IncidentDetails table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $IncidentDetailsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $IncidentDetailsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $IncidentDetailsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> entryId = const Value.absent(),
                Value<String> symptom = const Value.absent(),
                Value<String?> componentKey = const Value.absent(),
                Value<String> severity = const Value.absent(),
                Value<String?> resolvedByEntryId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IncidentDetailsCompanion(
                entryId: entryId,
                symptom: symptom,
                componentKey: componentKey,
                severity: severity,
                resolvedByEntryId: resolvedByEntryId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String entryId,
                required String symptom,
                Value<String?> componentKey = const Value.absent(),
                required String severity,
                Value<String?> resolvedByEntryId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IncidentDetailsCompanion.insert(
                entryId: entryId,
                symptom: symptom,
                componentKey: componentKey,
                severity: severity,
                resolvedByEntryId: resolvedByEntryId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<IncidentDetails, IncidentDetail>(table),
                  $IncidentDetailsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({entryId = false, resolvedByEntryId = false}) {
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
                        if (entryId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.entryId,
                                    referencedTable: $IncidentDetailsReferences
                                        ._entryIdTable(db),
                                    referencedColumn: $IncidentDetailsReferences
                                        ._entryIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (resolvedByEntryId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.resolvedByEntryId,
                                    referencedTable: $IncidentDetailsReferences
                                        ._resolvedByEntryIdTable(db),
                                    referencedColumn: $IncidentDetailsReferences
                                        ._resolvedByEntryIdTable(db)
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

typedef $IncidentDetailsProcessedTableManager =
    ProcessedTableManager<
      _$BaseRodaje,
      IncidentDetails,
      IncidentDetail,
      $IncidentDetailsFilterComposer,
      $IncidentDetailsOrderingComposer,
      $IncidentDetailsAnnotationComposer,
      $IncidentDetailsCreateCompanionBuilder,
      $IncidentDetailsUpdateCompanionBuilder,
      (IncidentDetail, $IncidentDetailsReferences),
      IncidentDetail,
      PrefetchHooks Function({bool entryId, bool resolvedByEntryId})
    >;
typedef $VehicleSpecsCreateCompanionBuilder =
    VehicleSpecsCompanion Function({
      required String id,
      required String vehicleId,
      required String specKey,
      Value<double?> valueNum,
      Value<String?> valueText,
      Value<String?> unit,
      required String sourceKind,
      Value<String?> sourceRef,
      required String validFrom,
      Value<String?> validTo,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String hlc,
      required String deviceId,
      Value<int> rowid,
    });
typedef $VehicleSpecsUpdateCompanionBuilder =
    VehicleSpecsCompanion Function({
      Value<String> id,
      Value<String> vehicleId,
      Value<String> specKey,
      Value<double?> valueNum,
      Value<String?> valueText,
      Value<String?> unit,
      Value<String> sourceKind,
      Value<String?> sourceRef,
      Value<String> validFrom,
      Value<String?> validTo,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> hlc,
      Value<String> deviceId,
      Value<int> rowid,
    });

final class $VehicleSpecsReferences
    extends BaseReferences<_$BaseRodaje, VehicleSpecs, VehicleSpec> {
  $VehicleSpecsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Vehicles _vehicleIdTable(_$BaseRodaje db) =>
      db.vehicles.createAlias('vehicle_specs__vehicle_id__vehicles__id');

  $VehiclesProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<String>('vehicle_id')!;

    final manager = $VehiclesTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $VehicleSpecsFilterComposer extends Composer<_$BaseRodaje, VehicleSpecs> {
  $VehicleSpecsFilterComposer({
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

  ColumnFilters<String> get specKey => $composableBuilder(
    column: $table.specKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get valueNum => $composableBuilder(
    column: $table.valueNum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valueText => $composableBuilder(
    column: $table.valueText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceKind => $composableBuilder(
    column: $table.sourceKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceRef => $composableBuilder(
    column: $table.sourceRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get validFrom => $composableBuilder(
    column: $table.validFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get validTo => $composableBuilder(
    column: $table.validTo,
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

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  $VehiclesFilterComposer get vehicleId {
    final $VehiclesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $VehiclesFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $VehicleSpecsOrderingComposer
    extends Composer<_$BaseRodaje, VehicleSpecs> {
  $VehicleSpecsOrderingComposer({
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

  ColumnOrderings<String> get specKey => $composableBuilder(
    column: $table.specKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get valueNum => $composableBuilder(
    column: $table.valueNum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valueText => $composableBuilder(
    column: $table.valueText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceKind => $composableBuilder(
    column: $table.sourceKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceRef => $composableBuilder(
    column: $table.sourceRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get validFrom => $composableBuilder(
    column: $table.validFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get validTo => $composableBuilder(
    column: $table.validTo,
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

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  $VehiclesOrderingComposer get vehicleId {
    final $VehiclesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $VehiclesOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $VehicleSpecsAnnotationComposer
    extends Composer<_$BaseRodaje, VehicleSpecs> {
  $VehicleSpecsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get specKey =>
      $composableBuilder(column: $table.specKey, builder: (column) => column);

  GeneratedColumn<double> get valueNum =>
      $composableBuilder(column: $table.valueNum, builder: (column) => column);

  GeneratedColumn<String> get valueText =>
      $composableBuilder(column: $table.valueText, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get sourceKind => $composableBuilder(
    column: $table.sourceKind,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceRef =>
      $composableBuilder(column: $table.sourceRef, builder: (column) => column);

  GeneratedColumn<String> get validFrom =>
      $composableBuilder(column: $table.validFrom, builder: (column) => column);

  GeneratedColumn<String> get validTo =>
      $composableBuilder(column: $table.validTo, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get hlc =>
      $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  $VehiclesAnnotationComposer get vehicleId {
    final $VehiclesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $VehiclesAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $VehicleSpecsTableManager
    extends
        RootTableManager<
          _$BaseRodaje,
          VehicleSpecs,
          VehicleSpec,
          $VehicleSpecsFilterComposer,
          $VehicleSpecsOrderingComposer,
          $VehicleSpecsAnnotationComposer,
          $VehicleSpecsCreateCompanionBuilder,
          $VehicleSpecsUpdateCompanionBuilder,
          (VehicleSpec, $VehicleSpecsReferences),
          VehicleSpec,
          PrefetchHooks Function({bool vehicleId})
        > {
  $VehicleSpecsTableManager(_$BaseRodaje db, VehicleSpecs table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $VehicleSpecsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $VehicleSpecsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $VehicleSpecsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String> specKey = const Value.absent(),
                Value<double?> valueNum = const Value.absent(),
                Value<String?> valueText = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<String> sourceKind = const Value.absent(),
                Value<String?> sourceRef = const Value.absent(),
                Value<String> validFrom = const Value.absent(),
                Value<String?> validTo = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> hlc = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehicleSpecsCompanion(
                id: id,
                vehicleId: vehicleId,
                specKey: specKey,
                valueNum: valueNum,
                valueText: valueText,
                unit: unit,
                sourceKind: sourceKind,
                sourceRef: sourceRef,
                validFrom: validFrom,
                validTo: validTo,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String vehicleId,
                required String specKey,
                Value<double?> valueNum = const Value.absent(),
                Value<String?> valueText = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                required String sourceKind,
                Value<String?> sourceRef = const Value.absent(),
                required String validFrom,
                Value<String?> validTo = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String hlc,
                required String deviceId,
                Value<int> rowid = const Value.absent(),
              }) => VehicleSpecsCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                specKey: specKey,
                valueNum: valueNum,
                valueText: valueText,
                unit: unit,
                sourceKind: sourceKind,
                sourceRef: sourceRef,
                validFrom: validFrom,
                validTo: validTo,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                hlc: hlc,
                deviceId: deviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<VehicleSpecs, VehicleSpec>(table),
                  $VehicleSpecsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false}) {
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
                    if (vehicleId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.vehicleId,
                                referencedTable: $VehicleSpecsReferences
                                    ._vehicleIdTable(db),
                                referencedColumn: $VehicleSpecsReferences
                                    ._vehicleIdTable(db)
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

typedef $VehicleSpecsProcessedTableManager =
    ProcessedTableManager<
      _$BaseRodaje,
      VehicleSpecs,
      VehicleSpec,
      $VehicleSpecsFilterComposer,
      $VehicleSpecsOrderingComposer,
      $VehicleSpecsAnnotationComposer,
      $VehicleSpecsCreateCompanionBuilder,
      $VehicleSpecsUpdateCompanionBuilder,
      (VehicleSpec, $VehicleSpecsReferences),
      VehicleSpec,
      PrefetchHooks Function({bool vehicleId})
    >;

class $BaseRodajeManager {
  final _$BaseRodaje _db;
  $BaseRodajeManager(this._db);
  $VehiclesTableManager get vehicles =>
      $VehiclesTableManager(_db, _db.vehicles);
  $OdometerSegmentsTableManager get odometerSegments =>
      $OdometerSegmentsTableManager(_db, _db.odometerSegments);
  $PlacesTableManager get places => $PlacesTableManager(_db, _db.places);
  $EntriesTableManager get entries => $EntriesTableManager(_db, _db.entries);
  $AttachmentsTableManager get attachments =>
      $AttachmentsTableManager(_db, _db.attachments);
  $ChangeLogTableManager get changeLog =>
      $ChangeLogTableManager(_db, _db.changeLog);
  $SyncConflictsTableManager get syncConflicts =>
      $SyncConflictsTableManager(_db, _db.syncConflicts);
  $AppSettingsTableManager get appSettings =>
      $AppSettingsTableManager(_db, _db.appSettings);
  $ReferenceValuesTableManager get referenceValues =>
      $ReferenceValuesTableManager(_db, _db.referenceValues);
  $AnomaliesTableManager get anomalies =>
      $AnomaliesTableManager(_db, _db.anomalies);
  $AnomalyEvidenceTableManager get anomalyEvidence =>
      $AnomalyEvidenceTableManager(_db, _db.anomalyEvidence);
  $MarketComparablesTableManager get marketComparables =>
      $MarketComparablesTableManager(_db, _db.marketComparables);
  $ProceduresTableManager get procedures =>
      $ProceduresTableManager(_db, _db.procedures);
  $MaintenanceTasksTableManager get maintenanceTasks =>
      $MaintenanceTasksTableManager(_db, _db.maintenanceTasks);
  $ExpenseCategoriesTableManager get expenseCategories =>
      $ExpenseCategoriesTableManager(_db, _db.expenseCategories);
  $CostLinesTableManager get costLines =>
      $CostLinesTableManager(_db, _db.costLines);
  $PartUsagesTableManager get partUsages =>
      $PartUsagesTableManager(_db, _db.partUsages);
  $MaintenancePlansTableManager get maintenancePlans =>
      $MaintenancePlansTableManager(_db, _db.maintenancePlans);
  $FuelFillsTableManager get fuelFills =>
      $FuelFillsTableManager(_db, _db.fuelFills);
  $MaintenanceDetailsTableManager get maintenanceDetails =>
      $MaintenanceDetailsTableManager(_db, _db.maintenanceDetails);
  $AdditiveDetailsTableManager get additiveDetails =>
      $AdditiveDetailsTableManager(_db, _db.additiveDetails);
  $WashDetailsTableManager get washDetails =>
      $WashDetailsTableManager(_db, _db.washDetails);
  $IncidentDetailsTableManager get incidentDetails =>
      $IncidentDetailsTableManager(_db, _db.incidentDetails);
  $VehicleSpecsTableManager get vehicleSpecs =>
      $VehicleSpecsTableManager(_db, _db.vehicleSpecs);
}

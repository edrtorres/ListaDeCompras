// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_datos.dart';

// ignore_for_file: type=lint
class $AjustesTable extends Ajustes with TableInfo<$AjustesTable, AjusteFila> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AjustesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _claveMeta = const VerificationMeta('clave');
  @override
  late final GeneratedColumn<String> clave = GeneratedColumn<String>(
    'clave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<String> valor = GeneratedColumn<String>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [clave, valor];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ajustes';
  @override
  VerificationContext validateIntegrity(
    Insertable<AjusteFila> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('clave')) {
      context.handle(
        _claveMeta,
        clave.isAcceptableOrUnknown(data['clave']!, _claveMeta),
      );
    } else if (isInserting) {
      context.missing(_claveMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clave};
  @override
  AjusteFila map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AjusteFila(
      clave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clave'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valor'],
      )!,
    );
  }

  @override
  $AjustesTable createAlias(String alias) {
    return $AjustesTable(attachedDatabase, alias);
  }
}

class AjusteFila extends DataClass implements Insertable<AjusteFila> {
  final String clave;
  final String valor;
  const AjusteFila({required this.clave, required this.valor});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['clave'] = Variable<String>(clave);
    map['valor'] = Variable<String>(valor);
    return map;
  }

  AjustesCompanion toCompanion(bool nullToAbsent) {
    return AjustesCompanion(clave: Value(clave), valor: Value(valor));
  }

  factory AjusteFila.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AjusteFila(
      clave: serializer.fromJson<String>(json['clave']),
      valor: serializer.fromJson<String>(json['valor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clave': serializer.toJson<String>(clave),
      'valor': serializer.toJson<String>(valor),
    };
  }

  AjusteFila copyWith({String? clave, String? valor}) =>
      AjusteFila(clave: clave ?? this.clave, valor: valor ?? this.valor);
  AjusteFila copyWithCompanion(AjustesCompanion data) {
    return AjusteFila(
      clave: data.clave.present ? data.clave.value : this.clave,
      valor: data.valor.present ? data.valor.value : this.valor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AjusteFila(')
          ..write('clave: $clave, ')
          ..write('valor: $valor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(clave, valor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AjusteFila &&
          other.clave == this.clave &&
          other.valor == this.valor);
}

class AjustesCompanion extends UpdateCompanion<AjusteFila> {
  final Value<String> clave;
  final Value<String> valor;
  final Value<int> rowid;
  const AjustesCompanion({
    this.clave = const Value.absent(),
    this.valor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AjustesCompanion.insert({
    required String clave,
    required String valor,
    this.rowid = const Value.absent(),
  }) : clave = Value(clave),
       valor = Value(valor);
  static Insertable<AjusteFila> custom({
    Expression<String>? clave,
    Expression<String>? valor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clave != null) 'clave': clave,
      if (valor != null) 'valor': valor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AjustesCompanion copyWith({
    Value<String>? clave,
    Value<String>? valor,
    Value<int>? rowid,
  }) {
    return AjustesCompanion(
      clave: clave ?? this.clave,
      valor: valor ?? this.valor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clave.present) {
      map['clave'] = Variable<String>(clave.value);
    }
    if (valor.present) {
      map['valor'] = Variable<String>(valor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AjustesCompanion(')
          ..write('clave: $clave, ')
          ..write('valor: $valor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TiendasTable extends Tiendas with TableInfo<$TiendasTable, TiendaFila> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TiendasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nombreNormalizadoMeta = const VerificationMeta(
    'nombreNormalizado',
  );
  @override
  late final GeneratedColumn<String> nombreNormalizado =
      GeneratedColumn<String>(
        'nombre_normalizado',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
      );
  static const VerificationMeta _activaMeta = const VerificationMeta('activa');
  @override
  late final GeneratedColumn<bool> activa = GeneratedColumn<bool>(
    'activa',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("activa" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _creadaEnMeta = const VerificationMeta(
    'creadaEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadaEn = GeneratedColumn<DateTime>(
    'creada_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nombre,
    nombreNormalizado,
    activa,
    creadaEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tiendas';
  @override
  VerificationContext validateIntegrity(
    Insertable<TiendaFila> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('nombre_normalizado')) {
      context.handle(
        _nombreNormalizadoMeta,
        nombreNormalizado.isAcceptableOrUnknown(
          data['nombre_normalizado']!,
          _nombreNormalizadoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nombreNormalizadoMeta);
    }
    if (data.containsKey('activa')) {
      context.handle(
        _activaMeta,
        activa.isAcceptableOrUnknown(data['activa']!, _activaMeta),
      );
    }
    if (data.containsKey('creada_en')) {
      context.handle(
        _creadaEnMeta,
        creadaEn.isAcceptableOrUnknown(data['creada_en']!, _creadaEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadaEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TiendaFila map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TiendaFila(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      nombreNormalizado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre_normalizado'],
      )!,
      activa: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}activa'],
      )!,
      creadaEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creada_en'],
      )!,
    );
  }

  @override
  $TiendasTable createAlias(String alias) {
    return $TiendasTable(attachedDatabase, alias);
  }
}

class TiendaFila extends DataClass implements Insertable<TiendaFila> {
  final int id;
  final String nombre;
  final String nombreNormalizado;

  /// Inactiva al bajar de Pro a gratis (RN-72): conserva sus precios.
  final bool activa;
  final DateTime creadaEn;
  const TiendaFila({
    required this.id,
    required this.nombre,
    required this.nombreNormalizado,
    required this.activa,
    required this.creadaEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    map['nombre_normalizado'] = Variable<String>(nombreNormalizado);
    map['activa'] = Variable<bool>(activa);
    map['creada_en'] = Variable<DateTime>(creadaEn);
    return map;
  }

  TiendasCompanion toCompanion(bool nullToAbsent) {
    return TiendasCompanion(
      id: Value(id),
      nombre: Value(nombre),
      nombreNormalizado: Value(nombreNormalizado),
      activa: Value(activa),
      creadaEn: Value(creadaEn),
    );
  }

  factory TiendaFila.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TiendaFila(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      nombreNormalizado: serializer.fromJson<String>(json['nombreNormalizado']),
      activa: serializer.fromJson<bool>(json['activa']),
      creadaEn: serializer.fromJson<DateTime>(json['creadaEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'nombreNormalizado': serializer.toJson<String>(nombreNormalizado),
      'activa': serializer.toJson<bool>(activa),
      'creadaEn': serializer.toJson<DateTime>(creadaEn),
    };
  }

  TiendaFila copyWith({
    int? id,
    String? nombre,
    String? nombreNormalizado,
    bool? activa,
    DateTime? creadaEn,
  }) => TiendaFila(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    nombreNormalizado: nombreNormalizado ?? this.nombreNormalizado,
    activa: activa ?? this.activa,
    creadaEn: creadaEn ?? this.creadaEn,
  );
  TiendaFila copyWithCompanion(TiendasCompanion data) {
    return TiendaFila(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      nombreNormalizado: data.nombreNormalizado.present
          ? data.nombreNormalizado.value
          : this.nombreNormalizado,
      activa: data.activa.present ? data.activa.value : this.activa,
      creadaEn: data.creadaEn.present ? data.creadaEn.value : this.creadaEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TiendaFila(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('nombreNormalizado: $nombreNormalizado, ')
          ..write('activa: $activa, ')
          ..write('creadaEn: $creadaEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, nombre, nombreNormalizado, activa, creadaEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TiendaFila &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.nombreNormalizado == this.nombreNormalizado &&
          other.activa == this.activa &&
          other.creadaEn == this.creadaEn);
}

class TiendasCompanion extends UpdateCompanion<TiendaFila> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<String> nombreNormalizado;
  final Value<bool> activa;
  final Value<DateTime> creadaEn;
  const TiendasCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.nombreNormalizado = const Value.absent(),
    this.activa = const Value.absent(),
    this.creadaEn = const Value.absent(),
  });
  TiendasCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    required String nombreNormalizado,
    this.activa = const Value.absent(),
    required DateTime creadaEn,
  }) : nombre = Value(nombre),
       nombreNormalizado = Value(nombreNormalizado),
       creadaEn = Value(creadaEn);
  static Insertable<TiendaFila> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<String>? nombreNormalizado,
    Expression<bool>? activa,
    Expression<DateTime>? creadaEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (nombreNormalizado != null) 'nombre_normalizado': nombreNormalizado,
      if (activa != null) 'activa': activa,
      if (creadaEn != null) 'creada_en': creadaEn,
    });
  }

  TiendasCompanion copyWith({
    Value<int>? id,
    Value<String>? nombre,
    Value<String>? nombreNormalizado,
    Value<bool>? activa,
    Value<DateTime>? creadaEn,
  }) {
    return TiendasCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      nombreNormalizado: nombreNormalizado ?? this.nombreNormalizado,
      activa: activa ?? this.activa,
      creadaEn: creadaEn ?? this.creadaEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (nombreNormalizado.present) {
      map['nombre_normalizado'] = Variable<String>(nombreNormalizado.value);
    }
    if (activa.present) {
      map['activa'] = Variable<bool>(activa.value);
    }
    if (creadaEn.present) {
      map['creada_en'] = Variable<DateTime>(creadaEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TiendasCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('nombreNormalizado: $nombreNormalizado, ')
          ..write('activa: $activa, ')
          ..write('creadaEn: $creadaEn')
          ..write(')'))
        .toString();
  }
}

class $ProductosTable extends Productos
    with TableInfo<$ProductosTable, ProductoFila> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nombreNormalizadoMeta = const VerificationMeta(
    'nombreNormalizado',
  );
  @override
  late final GeneratedColumn<String> nombreNormalizado =
      GeneratedColumn<String>(
        'nombre_normalizado',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
      );
  @override
  late final GeneratedColumnWithTypeConverter<Categoria, String> categoria =
      GeneratedColumn<String>(
        'categoria',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Categoria>($ProductosTable.$convertercategoria);
  @override
  late final GeneratedColumnWithTypeConverter<Unidad, String> unidadDefecto =
      GeneratedColumn<String>(
        'unidad_defecto',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Unidad>($ProductosTable.$converterunidadDefecto);
  static const VerificationMeta _presentacionMilesimasMeta =
      const VerificationMeta('presentacionMilesimas');
  @override
  late final GeneratedColumn<int> presentacionMilesimas = GeneratedColumn<int>(
    'presentacion_milesimas',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1000),
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nombre,
    nombreNormalizado,
    categoria,
    unidadDefecto,
    presentacionMilesimas,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'productos';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductoFila> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('nombre_normalizado')) {
      context.handle(
        _nombreNormalizadoMeta,
        nombreNormalizado.isAcceptableOrUnknown(
          data['nombre_normalizado']!,
          _nombreNormalizadoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nombreNormalizadoMeta);
    }
    if (data.containsKey('presentacion_milesimas')) {
      context.handle(
        _presentacionMilesimasMeta,
        presentacionMilesimas.isAcceptableOrUnknown(
          data['presentacion_milesimas']!,
          _presentacionMilesimasMeta,
        ),
      );
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductoFila map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductoFila(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      nombreNormalizado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre_normalizado'],
      )!,
      categoria: $ProductosTable.$convertercategoria.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}categoria'],
        )!,
      ),
      unidadDefecto: $ProductosTable.$converterunidadDefecto.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}unidad_defecto'],
        )!,
      ),
      presentacionMilesimas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}presentacion_milesimas'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  $ProductosTable createAlias(String alias) {
    return $ProductosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Categoria, String, String> $convertercategoria =
      const EnumNameConverter<Categoria>(Categoria.values);
  static JsonTypeConverter2<Unidad, String, String> $converterunidadDefecto =
      const EnumNameConverter<Unidad>(Unidad.values);
}

class ProductoFila extends DataClass implements Insertable<ProductoFila> {
  final int id;
  final String nombre;
  final String nombreNormalizado;
  final Categoria categoria;

  /// RN-34: unidad de la presentación; todos los precios son por ella.
  final Unidad unidadDefecto;

  /// RN-34: cantidad de la presentación en milésimas (1 = 1000).
  final int presentacionMilesimas;
  final DateTime creadoEn;
  const ProductoFila({
    required this.id,
    required this.nombre,
    required this.nombreNormalizado,
    required this.categoria,
    required this.unidadDefecto,
    required this.presentacionMilesimas,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    map['nombre_normalizado'] = Variable<String>(nombreNormalizado);
    {
      map['categoria'] = Variable<String>(
        $ProductosTable.$convertercategoria.toSql(categoria),
      );
    }
    {
      map['unidad_defecto'] = Variable<String>(
        $ProductosTable.$converterunidadDefecto.toSql(unidadDefecto),
      );
    }
    map['presentacion_milesimas'] = Variable<int>(presentacionMilesimas);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    return map;
  }

  ProductosCompanion toCompanion(bool nullToAbsent) {
    return ProductosCompanion(
      id: Value(id),
      nombre: Value(nombre),
      nombreNormalizado: Value(nombreNormalizado),
      categoria: Value(categoria),
      unidadDefecto: Value(unidadDefecto),
      presentacionMilesimas: Value(presentacionMilesimas),
      creadoEn: Value(creadoEn),
    );
  }

  factory ProductoFila.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductoFila(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      nombreNormalizado: serializer.fromJson<String>(json['nombreNormalizado']),
      categoria: $ProductosTable.$convertercategoria.fromJson(
        serializer.fromJson<String>(json['categoria']),
      ),
      unidadDefecto: $ProductosTable.$converterunidadDefecto.fromJson(
        serializer.fromJson<String>(json['unidadDefecto']),
      ),
      presentacionMilesimas: serializer.fromJson<int>(
        json['presentacionMilesimas'],
      ),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'nombreNormalizado': serializer.toJson<String>(nombreNormalizado),
      'categoria': serializer.toJson<String>(
        $ProductosTable.$convertercategoria.toJson(categoria),
      ),
      'unidadDefecto': serializer.toJson<String>(
        $ProductosTable.$converterunidadDefecto.toJson(unidadDefecto),
      ),
      'presentacionMilesimas': serializer.toJson<int>(presentacionMilesimas),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
    };
  }

  ProductoFila copyWith({
    int? id,
    String? nombre,
    String? nombreNormalizado,
    Categoria? categoria,
    Unidad? unidadDefecto,
    int? presentacionMilesimas,
    DateTime? creadoEn,
  }) => ProductoFila(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    nombreNormalizado: nombreNormalizado ?? this.nombreNormalizado,
    categoria: categoria ?? this.categoria,
    unidadDefecto: unidadDefecto ?? this.unidadDefecto,
    presentacionMilesimas: presentacionMilesimas ?? this.presentacionMilesimas,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  ProductoFila copyWithCompanion(ProductosCompanion data) {
    return ProductoFila(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      nombreNormalizado: data.nombreNormalizado.present
          ? data.nombreNormalizado.value
          : this.nombreNormalizado,
      categoria: data.categoria.present ? data.categoria.value : this.categoria,
      unidadDefecto: data.unidadDefecto.present
          ? data.unidadDefecto.value
          : this.unidadDefecto,
      presentacionMilesimas: data.presentacionMilesimas.present
          ? data.presentacionMilesimas.value
          : this.presentacionMilesimas,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductoFila(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('nombreNormalizado: $nombreNormalizado, ')
          ..write('categoria: $categoria, ')
          ..write('unidadDefecto: $unidadDefecto, ')
          ..write('presentacionMilesimas: $presentacionMilesimas, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nombre,
    nombreNormalizado,
    categoria,
    unidadDefecto,
    presentacionMilesimas,
    creadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductoFila &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.nombreNormalizado == this.nombreNormalizado &&
          other.categoria == this.categoria &&
          other.unidadDefecto == this.unidadDefecto &&
          other.presentacionMilesimas == this.presentacionMilesimas &&
          other.creadoEn == this.creadoEn);
}

class ProductosCompanion extends UpdateCompanion<ProductoFila> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<String> nombreNormalizado;
  final Value<Categoria> categoria;
  final Value<Unidad> unidadDefecto;
  final Value<int> presentacionMilesimas;
  final Value<DateTime> creadoEn;
  const ProductosCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.nombreNormalizado = const Value.absent(),
    this.categoria = const Value.absent(),
    this.unidadDefecto = const Value.absent(),
    this.presentacionMilesimas = const Value.absent(),
    this.creadoEn = const Value.absent(),
  });
  ProductosCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    required String nombreNormalizado,
    required Categoria categoria,
    required Unidad unidadDefecto,
    this.presentacionMilesimas = const Value.absent(),
    required DateTime creadoEn,
  }) : nombre = Value(nombre),
       nombreNormalizado = Value(nombreNormalizado),
       categoria = Value(categoria),
       unidadDefecto = Value(unidadDefecto),
       creadoEn = Value(creadoEn);
  static Insertable<ProductoFila> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<String>? nombreNormalizado,
    Expression<String>? categoria,
    Expression<String>? unidadDefecto,
    Expression<int>? presentacionMilesimas,
    Expression<DateTime>? creadoEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (nombreNormalizado != null) 'nombre_normalizado': nombreNormalizado,
      if (categoria != null) 'categoria': categoria,
      if (unidadDefecto != null) 'unidad_defecto': unidadDefecto,
      if (presentacionMilesimas != null)
        'presentacion_milesimas': presentacionMilesimas,
      if (creadoEn != null) 'creado_en': creadoEn,
    });
  }

  ProductosCompanion copyWith({
    Value<int>? id,
    Value<String>? nombre,
    Value<String>? nombreNormalizado,
    Value<Categoria>? categoria,
    Value<Unidad>? unidadDefecto,
    Value<int>? presentacionMilesimas,
    Value<DateTime>? creadoEn,
  }) {
    return ProductosCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      nombreNormalizado: nombreNormalizado ?? this.nombreNormalizado,
      categoria: categoria ?? this.categoria,
      unidadDefecto: unidadDefecto ?? this.unidadDefecto,
      presentacionMilesimas:
          presentacionMilesimas ?? this.presentacionMilesimas,
      creadoEn: creadoEn ?? this.creadoEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (nombreNormalizado.present) {
      map['nombre_normalizado'] = Variable<String>(nombreNormalizado.value);
    }
    if (categoria.present) {
      map['categoria'] = Variable<String>(
        $ProductosTable.$convertercategoria.toSql(categoria.value),
      );
    }
    if (unidadDefecto.present) {
      map['unidad_defecto'] = Variable<String>(
        $ProductosTable.$converterunidadDefecto.toSql(unidadDefecto.value),
      );
    }
    if (presentacionMilesimas.present) {
      map['presentacion_milesimas'] = Variable<int>(
        presentacionMilesimas.value,
      );
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductosCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('nombreNormalizado: $nombreNormalizado, ')
          ..write('categoria: $categoria, ')
          ..write('unidadDefecto: $unidadDefecto, ')
          ..write('presentacionMilesimas: $presentacionMilesimas, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }
}

class $PreciosTable extends Precios with TableInfo<$PreciosTable, PrecioFila> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PreciosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _productoIdMeta = const VerificationMeta(
    'productoId',
  );
  @override
  late final GeneratedColumn<int> productoId = GeneratedColumn<int>(
    'producto_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES productos (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tiendaIdMeta = const VerificationMeta(
    'tiendaId',
  );
  @override
  late final GeneratedColumn<int> tiendaId = GeneratedColumn<int>(
    'tienda_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tiendas (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _montoCentavosMeta = const VerificationMeta(
    'montoCentavos',
  );
  @override
  late final GeneratedColumn<int> montoCentavos = GeneratedColumn<int>(
    'monto_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cantidadMilesimasMeta = const VerificationMeta(
    'cantidadMilesimas',
  );
  @override
  late final GeneratedColumn<int> cantidadMilesimas = GeneratedColumn<int>(
    'cantidad_milesimas',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Unidad, String> unidad =
      GeneratedColumn<String>(
        'unidad',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Unidad>($PreciosTable.$converterunidad);
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productoId,
    tiendaId,
    montoCentavos,
    cantidadMilesimas,
    unidad,
    fecha,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'precios';
  @override
  VerificationContext validateIntegrity(
    Insertable<PrecioFila> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('producto_id')) {
      context.handle(
        _productoIdMeta,
        productoId.isAcceptableOrUnknown(data['producto_id']!, _productoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productoIdMeta);
    }
    if (data.containsKey('tienda_id')) {
      context.handle(
        _tiendaIdMeta,
        tiendaId.isAcceptableOrUnknown(data['tienda_id']!, _tiendaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tiendaIdMeta);
    }
    if (data.containsKey('monto_centavos')) {
      context.handle(
        _montoCentavosMeta,
        montoCentavos.isAcceptableOrUnknown(
          data['monto_centavos']!,
          _montoCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_montoCentavosMeta);
    }
    if (data.containsKey('cantidad_milesimas')) {
      context.handle(
        _cantidadMilesimasMeta,
        cantidadMilesimas.isAcceptableOrUnknown(
          data['cantidad_milesimas']!,
          _cantidadMilesimasMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cantidadMilesimasMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {productoId, tiendaId},
  ];
  @override
  PrecioFila map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrecioFila(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      productoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}producto_id'],
      )!,
      tiendaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tienda_id'],
      )!,
      montoCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monto_centavos'],
      )!,
      cantidadMilesimas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cantidad_milesimas'],
      )!,
      unidad: $PreciosTable.$converterunidad.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}unidad'],
        )!,
      ),
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      )!,
    );
  }

  @override
  $PreciosTable createAlias(String alias) {
    return $PreciosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Unidad, String, String> $converterunidad =
      const EnumNameConverter<Unidad>(Unidad.values);
}

class PrecioFila extends DataClass implements Insertable<PrecioFila> {
  final int id;
  final int productoId;
  final int tiendaId;
  final int montoCentavos;
  final int cantidadMilesimas;
  final Unidad unidad;
  final DateTime fecha;
  const PrecioFila({
    required this.id,
    required this.productoId,
    required this.tiendaId,
    required this.montoCentavos,
    required this.cantidadMilesimas,
    required this.unidad,
    required this.fecha,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['producto_id'] = Variable<int>(productoId);
    map['tienda_id'] = Variable<int>(tiendaId);
    map['monto_centavos'] = Variable<int>(montoCentavos);
    map['cantidad_milesimas'] = Variable<int>(cantidadMilesimas);
    {
      map['unidad'] = Variable<String>(
        $PreciosTable.$converterunidad.toSql(unidad),
      );
    }
    map['fecha'] = Variable<DateTime>(fecha);
    return map;
  }

  PreciosCompanion toCompanion(bool nullToAbsent) {
    return PreciosCompanion(
      id: Value(id),
      productoId: Value(productoId),
      tiendaId: Value(tiendaId),
      montoCentavos: Value(montoCentavos),
      cantidadMilesimas: Value(cantidadMilesimas),
      unidad: Value(unidad),
      fecha: Value(fecha),
    );
  }

  factory PrecioFila.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrecioFila(
      id: serializer.fromJson<int>(json['id']),
      productoId: serializer.fromJson<int>(json['productoId']),
      tiendaId: serializer.fromJson<int>(json['tiendaId']),
      montoCentavos: serializer.fromJson<int>(json['montoCentavos']),
      cantidadMilesimas: serializer.fromJson<int>(json['cantidadMilesimas']),
      unidad: $PreciosTable.$converterunidad.fromJson(
        serializer.fromJson<String>(json['unidad']),
      ),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'productoId': serializer.toJson<int>(productoId),
      'tiendaId': serializer.toJson<int>(tiendaId),
      'montoCentavos': serializer.toJson<int>(montoCentavos),
      'cantidadMilesimas': serializer.toJson<int>(cantidadMilesimas),
      'unidad': serializer.toJson<String>(
        $PreciosTable.$converterunidad.toJson(unidad),
      ),
      'fecha': serializer.toJson<DateTime>(fecha),
    };
  }

  PrecioFila copyWith({
    int? id,
    int? productoId,
    int? tiendaId,
    int? montoCentavos,
    int? cantidadMilesimas,
    Unidad? unidad,
    DateTime? fecha,
  }) => PrecioFila(
    id: id ?? this.id,
    productoId: productoId ?? this.productoId,
    tiendaId: tiendaId ?? this.tiendaId,
    montoCentavos: montoCentavos ?? this.montoCentavos,
    cantidadMilesimas: cantidadMilesimas ?? this.cantidadMilesimas,
    unidad: unidad ?? this.unidad,
    fecha: fecha ?? this.fecha,
  );
  PrecioFila copyWithCompanion(PreciosCompanion data) {
    return PrecioFila(
      id: data.id.present ? data.id.value : this.id,
      productoId: data.productoId.present
          ? data.productoId.value
          : this.productoId,
      tiendaId: data.tiendaId.present ? data.tiendaId.value : this.tiendaId,
      montoCentavos: data.montoCentavos.present
          ? data.montoCentavos.value
          : this.montoCentavos,
      cantidadMilesimas: data.cantidadMilesimas.present
          ? data.cantidadMilesimas.value
          : this.cantidadMilesimas,
      unidad: data.unidad.present ? data.unidad.value : this.unidad,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrecioFila(')
          ..write('id: $id, ')
          ..write('productoId: $productoId, ')
          ..write('tiendaId: $tiendaId, ')
          ..write('montoCentavos: $montoCentavos, ')
          ..write('cantidadMilesimas: $cantidadMilesimas, ')
          ..write('unidad: $unidad, ')
          ..write('fecha: $fecha')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    productoId,
    tiendaId,
    montoCentavos,
    cantidadMilesimas,
    unidad,
    fecha,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrecioFila &&
          other.id == this.id &&
          other.productoId == this.productoId &&
          other.tiendaId == this.tiendaId &&
          other.montoCentavos == this.montoCentavos &&
          other.cantidadMilesimas == this.cantidadMilesimas &&
          other.unidad == this.unidad &&
          other.fecha == this.fecha);
}

class PreciosCompanion extends UpdateCompanion<PrecioFila> {
  final Value<int> id;
  final Value<int> productoId;
  final Value<int> tiendaId;
  final Value<int> montoCentavos;
  final Value<int> cantidadMilesimas;
  final Value<Unidad> unidad;
  final Value<DateTime> fecha;
  const PreciosCompanion({
    this.id = const Value.absent(),
    this.productoId = const Value.absent(),
    this.tiendaId = const Value.absent(),
    this.montoCentavos = const Value.absent(),
    this.cantidadMilesimas = const Value.absent(),
    this.unidad = const Value.absent(),
    this.fecha = const Value.absent(),
  });
  PreciosCompanion.insert({
    this.id = const Value.absent(),
    required int productoId,
    required int tiendaId,
    required int montoCentavos,
    required int cantidadMilesimas,
    required Unidad unidad,
    required DateTime fecha,
  }) : productoId = Value(productoId),
       tiendaId = Value(tiendaId),
       montoCentavos = Value(montoCentavos),
       cantidadMilesimas = Value(cantidadMilesimas),
       unidad = Value(unidad),
       fecha = Value(fecha);
  static Insertable<PrecioFila> custom({
    Expression<int>? id,
    Expression<int>? productoId,
    Expression<int>? tiendaId,
    Expression<int>? montoCentavos,
    Expression<int>? cantidadMilesimas,
    Expression<String>? unidad,
    Expression<DateTime>? fecha,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productoId != null) 'producto_id': productoId,
      if (tiendaId != null) 'tienda_id': tiendaId,
      if (montoCentavos != null) 'monto_centavos': montoCentavos,
      if (cantidadMilesimas != null) 'cantidad_milesimas': cantidadMilesimas,
      if (unidad != null) 'unidad': unidad,
      if (fecha != null) 'fecha': fecha,
    });
  }

  PreciosCompanion copyWith({
    Value<int>? id,
    Value<int>? productoId,
    Value<int>? tiendaId,
    Value<int>? montoCentavos,
    Value<int>? cantidadMilesimas,
    Value<Unidad>? unidad,
    Value<DateTime>? fecha,
  }) {
    return PreciosCompanion(
      id: id ?? this.id,
      productoId: productoId ?? this.productoId,
      tiendaId: tiendaId ?? this.tiendaId,
      montoCentavos: montoCentavos ?? this.montoCentavos,
      cantidadMilesimas: cantidadMilesimas ?? this.cantidadMilesimas,
      unidad: unidad ?? this.unidad,
      fecha: fecha ?? this.fecha,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (productoId.present) {
      map['producto_id'] = Variable<int>(productoId.value);
    }
    if (tiendaId.present) {
      map['tienda_id'] = Variable<int>(tiendaId.value);
    }
    if (montoCentavos.present) {
      map['monto_centavos'] = Variable<int>(montoCentavos.value);
    }
    if (cantidadMilesimas.present) {
      map['cantidad_milesimas'] = Variable<int>(cantidadMilesimas.value);
    }
    if (unidad.present) {
      map['unidad'] = Variable<String>(
        $PreciosTable.$converterunidad.toSql(unidad.value),
      );
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PreciosCompanion(')
          ..write('id: $id, ')
          ..write('productoId: $productoId, ')
          ..write('tiendaId: $tiendaId, ')
          ..write('montoCentavos: $montoCentavos, ')
          ..write('cantidadMilesimas: $cantidadMilesimas, ')
          ..write('unidad: $unidad, ')
          ..write('fecha: $fecha')
          ..write(')'))
        .toString();
  }
}

class $HistorialPreciosTable extends HistorialPrecios
    with TableInfo<$HistorialPreciosTable, HistorialPrecioFila> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HistorialPreciosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _productoIdMeta = const VerificationMeta(
    'productoId',
  );
  @override
  late final GeneratedColumn<int> productoId = GeneratedColumn<int>(
    'producto_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES productos (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tiendaIdMeta = const VerificationMeta(
    'tiendaId',
  );
  @override
  late final GeneratedColumn<int> tiendaId = GeneratedColumn<int>(
    'tienda_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tiendas (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _montoCentavosMeta = const VerificationMeta(
    'montoCentavos',
  );
  @override
  late final GeneratedColumn<int> montoCentavos = GeneratedColumn<int>(
    'monto_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cantidadMilesimasMeta = const VerificationMeta(
    'cantidadMilesimas',
  );
  @override
  late final GeneratedColumn<int> cantidadMilesimas = GeneratedColumn<int>(
    'cantidad_milesimas',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Unidad, String> unidad =
      GeneratedColumn<String>(
        'unidad',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Unidad>($HistorialPreciosTable.$converterunidad);
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productoId,
    tiendaId,
    montoCentavos,
    cantidadMilesimas,
    unidad,
    fecha,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'historial_precios';
  @override
  VerificationContext validateIntegrity(
    Insertable<HistorialPrecioFila> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('producto_id')) {
      context.handle(
        _productoIdMeta,
        productoId.isAcceptableOrUnknown(data['producto_id']!, _productoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productoIdMeta);
    }
    if (data.containsKey('tienda_id')) {
      context.handle(
        _tiendaIdMeta,
        tiendaId.isAcceptableOrUnknown(data['tienda_id']!, _tiendaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tiendaIdMeta);
    }
    if (data.containsKey('monto_centavos')) {
      context.handle(
        _montoCentavosMeta,
        montoCentavos.isAcceptableOrUnknown(
          data['monto_centavos']!,
          _montoCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_montoCentavosMeta);
    }
    if (data.containsKey('cantidad_milesimas')) {
      context.handle(
        _cantidadMilesimasMeta,
        cantidadMilesimas.isAcceptableOrUnknown(
          data['cantidad_milesimas']!,
          _cantidadMilesimasMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cantidadMilesimasMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HistorialPrecioFila map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HistorialPrecioFila(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      productoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}producto_id'],
      )!,
      tiendaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tienda_id'],
      )!,
      montoCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monto_centavos'],
      )!,
      cantidadMilesimas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cantidad_milesimas'],
      )!,
      unidad: $HistorialPreciosTable.$converterunidad.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}unidad'],
        )!,
      ),
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      )!,
    );
  }

  @override
  $HistorialPreciosTable createAlias(String alias) {
    return $HistorialPreciosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Unidad, String, String> $converterunidad =
      const EnumNameConverter<Unidad>(Unidad.values);
}

class HistorialPrecioFila extends DataClass
    implements Insertable<HistorialPrecioFila> {
  final int id;
  final int productoId;
  final int tiendaId;
  final int montoCentavos;
  final int cantidadMilesimas;
  final Unidad unidad;
  final DateTime fecha;
  const HistorialPrecioFila({
    required this.id,
    required this.productoId,
    required this.tiendaId,
    required this.montoCentavos,
    required this.cantidadMilesimas,
    required this.unidad,
    required this.fecha,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['producto_id'] = Variable<int>(productoId);
    map['tienda_id'] = Variable<int>(tiendaId);
    map['monto_centavos'] = Variable<int>(montoCentavos);
    map['cantidad_milesimas'] = Variable<int>(cantidadMilesimas);
    {
      map['unidad'] = Variable<String>(
        $HistorialPreciosTable.$converterunidad.toSql(unidad),
      );
    }
    map['fecha'] = Variable<DateTime>(fecha);
    return map;
  }

  HistorialPreciosCompanion toCompanion(bool nullToAbsent) {
    return HistorialPreciosCompanion(
      id: Value(id),
      productoId: Value(productoId),
      tiendaId: Value(tiendaId),
      montoCentavos: Value(montoCentavos),
      cantidadMilesimas: Value(cantidadMilesimas),
      unidad: Value(unidad),
      fecha: Value(fecha),
    );
  }

  factory HistorialPrecioFila.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HistorialPrecioFila(
      id: serializer.fromJson<int>(json['id']),
      productoId: serializer.fromJson<int>(json['productoId']),
      tiendaId: serializer.fromJson<int>(json['tiendaId']),
      montoCentavos: serializer.fromJson<int>(json['montoCentavos']),
      cantidadMilesimas: serializer.fromJson<int>(json['cantidadMilesimas']),
      unidad: $HistorialPreciosTable.$converterunidad.fromJson(
        serializer.fromJson<String>(json['unidad']),
      ),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'productoId': serializer.toJson<int>(productoId),
      'tiendaId': serializer.toJson<int>(tiendaId),
      'montoCentavos': serializer.toJson<int>(montoCentavos),
      'cantidadMilesimas': serializer.toJson<int>(cantidadMilesimas),
      'unidad': serializer.toJson<String>(
        $HistorialPreciosTable.$converterunidad.toJson(unidad),
      ),
      'fecha': serializer.toJson<DateTime>(fecha),
    };
  }

  HistorialPrecioFila copyWith({
    int? id,
    int? productoId,
    int? tiendaId,
    int? montoCentavos,
    int? cantidadMilesimas,
    Unidad? unidad,
    DateTime? fecha,
  }) => HistorialPrecioFila(
    id: id ?? this.id,
    productoId: productoId ?? this.productoId,
    tiendaId: tiendaId ?? this.tiendaId,
    montoCentavos: montoCentavos ?? this.montoCentavos,
    cantidadMilesimas: cantidadMilesimas ?? this.cantidadMilesimas,
    unidad: unidad ?? this.unidad,
    fecha: fecha ?? this.fecha,
  );
  HistorialPrecioFila copyWithCompanion(HistorialPreciosCompanion data) {
    return HistorialPrecioFila(
      id: data.id.present ? data.id.value : this.id,
      productoId: data.productoId.present
          ? data.productoId.value
          : this.productoId,
      tiendaId: data.tiendaId.present ? data.tiendaId.value : this.tiendaId,
      montoCentavos: data.montoCentavos.present
          ? data.montoCentavos.value
          : this.montoCentavos,
      cantidadMilesimas: data.cantidadMilesimas.present
          ? data.cantidadMilesimas.value
          : this.cantidadMilesimas,
      unidad: data.unidad.present ? data.unidad.value : this.unidad,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HistorialPrecioFila(')
          ..write('id: $id, ')
          ..write('productoId: $productoId, ')
          ..write('tiendaId: $tiendaId, ')
          ..write('montoCentavos: $montoCentavos, ')
          ..write('cantidadMilesimas: $cantidadMilesimas, ')
          ..write('unidad: $unidad, ')
          ..write('fecha: $fecha')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    productoId,
    tiendaId,
    montoCentavos,
    cantidadMilesimas,
    unidad,
    fecha,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HistorialPrecioFila &&
          other.id == this.id &&
          other.productoId == this.productoId &&
          other.tiendaId == this.tiendaId &&
          other.montoCentavos == this.montoCentavos &&
          other.cantidadMilesimas == this.cantidadMilesimas &&
          other.unidad == this.unidad &&
          other.fecha == this.fecha);
}

class HistorialPreciosCompanion extends UpdateCompanion<HistorialPrecioFila> {
  final Value<int> id;
  final Value<int> productoId;
  final Value<int> tiendaId;
  final Value<int> montoCentavos;
  final Value<int> cantidadMilesimas;
  final Value<Unidad> unidad;
  final Value<DateTime> fecha;
  const HistorialPreciosCompanion({
    this.id = const Value.absent(),
    this.productoId = const Value.absent(),
    this.tiendaId = const Value.absent(),
    this.montoCentavos = const Value.absent(),
    this.cantidadMilesimas = const Value.absent(),
    this.unidad = const Value.absent(),
    this.fecha = const Value.absent(),
  });
  HistorialPreciosCompanion.insert({
    this.id = const Value.absent(),
    required int productoId,
    required int tiendaId,
    required int montoCentavos,
    required int cantidadMilesimas,
    required Unidad unidad,
    required DateTime fecha,
  }) : productoId = Value(productoId),
       tiendaId = Value(tiendaId),
       montoCentavos = Value(montoCentavos),
       cantidadMilesimas = Value(cantidadMilesimas),
       unidad = Value(unidad),
       fecha = Value(fecha);
  static Insertable<HistorialPrecioFila> custom({
    Expression<int>? id,
    Expression<int>? productoId,
    Expression<int>? tiendaId,
    Expression<int>? montoCentavos,
    Expression<int>? cantidadMilesimas,
    Expression<String>? unidad,
    Expression<DateTime>? fecha,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productoId != null) 'producto_id': productoId,
      if (tiendaId != null) 'tienda_id': tiendaId,
      if (montoCentavos != null) 'monto_centavos': montoCentavos,
      if (cantidadMilesimas != null) 'cantidad_milesimas': cantidadMilesimas,
      if (unidad != null) 'unidad': unidad,
      if (fecha != null) 'fecha': fecha,
    });
  }

  HistorialPreciosCompanion copyWith({
    Value<int>? id,
    Value<int>? productoId,
    Value<int>? tiendaId,
    Value<int>? montoCentavos,
    Value<int>? cantidadMilesimas,
    Value<Unidad>? unidad,
    Value<DateTime>? fecha,
  }) {
    return HistorialPreciosCompanion(
      id: id ?? this.id,
      productoId: productoId ?? this.productoId,
      tiendaId: tiendaId ?? this.tiendaId,
      montoCentavos: montoCentavos ?? this.montoCentavos,
      cantidadMilesimas: cantidadMilesimas ?? this.cantidadMilesimas,
      unidad: unidad ?? this.unidad,
      fecha: fecha ?? this.fecha,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (productoId.present) {
      map['producto_id'] = Variable<int>(productoId.value);
    }
    if (tiendaId.present) {
      map['tienda_id'] = Variable<int>(tiendaId.value);
    }
    if (montoCentavos.present) {
      map['monto_centavos'] = Variable<int>(montoCentavos.value);
    }
    if (cantidadMilesimas.present) {
      map['cantidad_milesimas'] = Variable<int>(cantidadMilesimas.value);
    }
    if (unidad.present) {
      map['unidad'] = Variable<String>(
        $HistorialPreciosTable.$converterunidad.toSql(unidad.value),
      );
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HistorialPreciosCompanion(')
          ..write('id: $id, ')
          ..write('productoId: $productoId, ')
          ..write('tiendaId: $tiendaId, ')
          ..write('montoCentavos: $montoCentavos, ')
          ..write('cantidadMilesimas: $cantidadMilesimas, ')
          ..write('unidad: $unidad, ')
          ..write('fecha: $fecha')
          ..write(')'))
        .toString();
  }
}

class $ListasTable extends Listas with TableInfo<$ListasTable, ListaFila> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ListasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _presupuestoCentavosMeta =
      const VerificationMeta('presupuestoCentavos');
  @override
  late final GeneratedColumn<int> presupuestoCentavos = GeneratedColumn<int>(
    'presupuesto_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivadaMeta = const VerificationMeta(
    'archivada',
  );
  @override
  late final GeneratedColumn<bool> archivada = GeneratedColumn<bool>(
    'archivada',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archivada" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _creadaEnMeta = const VerificationMeta(
    'creadaEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadaEn = GeneratedColumn<DateTime>(
    'creada_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _archivadaEnMeta = const VerificationMeta(
    'archivadaEn',
  );
  @override
  late final GeneratedColumn<DateTime> archivadaEn = GeneratedColumn<DateTime>(
    'archivada_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nombre,
    presupuestoCentavos,
    archivada,
    creadaEn,
    archivadaEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'listas';
  @override
  VerificationContext validateIntegrity(
    Insertable<ListaFila> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('presupuesto_centavos')) {
      context.handle(
        _presupuestoCentavosMeta,
        presupuestoCentavos.isAcceptableOrUnknown(
          data['presupuesto_centavos']!,
          _presupuestoCentavosMeta,
        ),
      );
    }
    if (data.containsKey('archivada')) {
      context.handle(
        _archivadaMeta,
        archivada.isAcceptableOrUnknown(data['archivada']!, _archivadaMeta),
      );
    }
    if (data.containsKey('creada_en')) {
      context.handle(
        _creadaEnMeta,
        creadaEn.isAcceptableOrUnknown(data['creada_en']!, _creadaEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadaEnMeta);
    }
    if (data.containsKey('archivada_en')) {
      context.handle(
        _archivadaEnMeta,
        archivadaEn.isAcceptableOrUnknown(
          data['archivada_en']!,
          _archivadaEnMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ListaFila map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ListaFila(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      presupuestoCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}presupuesto_centavos'],
      ),
      archivada: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archivada'],
      )!,
      creadaEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creada_en'],
      )!,
      archivadaEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}archivada_en'],
      ),
    );
  }

  @override
  $ListasTable createAlias(String alias) {
    return $ListasTable(attachedDatabase, alias);
  }
}

class ListaFila extends DataClass implements Insertable<ListaFila> {
  final int id;
  final String nombre;
  final int? presupuestoCentavos;
  final bool archivada;
  final DateTime creadaEn;
  final DateTime? archivadaEn;
  const ListaFila({
    required this.id,
    required this.nombre,
    this.presupuestoCentavos,
    required this.archivada,
    required this.creadaEn,
    this.archivadaEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    if (!nullToAbsent || presupuestoCentavos != null) {
      map['presupuesto_centavos'] = Variable<int>(presupuestoCentavos);
    }
    map['archivada'] = Variable<bool>(archivada);
    map['creada_en'] = Variable<DateTime>(creadaEn);
    if (!nullToAbsent || archivadaEn != null) {
      map['archivada_en'] = Variable<DateTime>(archivadaEn);
    }
    return map;
  }

  ListasCompanion toCompanion(bool nullToAbsent) {
    return ListasCompanion(
      id: Value(id),
      nombre: Value(nombre),
      presupuestoCentavos: presupuestoCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(presupuestoCentavos),
      archivada: Value(archivada),
      creadaEn: Value(creadaEn),
      archivadaEn: archivadaEn == null && nullToAbsent
          ? const Value.absent()
          : Value(archivadaEn),
    );
  }

  factory ListaFila.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ListaFila(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      presupuestoCentavos: serializer.fromJson<int?>(
        json['presupuestoCentavos'],
      ),
      archivada: serializer.fromJson<bool>(json['archivada']),
      creadaEn: serializer.fromJson<DateTime>(json['creadaEn']),
      archivadaEn: serializer.fromJson<DateTime?>(json['archivadaEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'presupuestoCentavos': serializer.toJson<int?>(presupuestoCentavos),
      'archivada': serializer.toJson<bool>(archivada),
      'creadaEn': serializer.toJson<DateTime>(creadaEn),
      'archivadaEn': serializer.toJson<DateTime?>(archivadaEn),
    };
  }

  ListaFila copyWith({
    int? id,
    String? nombre,
    Value<int?> presupuestoCentavos = const Value.absent(),
    bool? archivada,
    DateTime? creadaEn,
    Value<DateTime?> archivadaEn = const Value.absent(),
  }) => ListaFila(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    presupuestoCentavos: presupuestoCentavos.present
        ? presupuestoCentavos.value
        : this.presupuestoCentavos,
    archivada: archivada ?? this.archivada,
    creadaEn: creadaEn ?? this.creadaEn,
    archivadaEn: archivadaEn.present ? archivadaEn.value : this.archivadaEn,
  );
  ListaFila copyWithCompanion(ListasCompanion data) {
    return ListaFila(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      presupuestoCentavos: data.presupuestoCentavos.present
          ? data.presupuestoCentavos.value
          : this.presupuestoCentavos,
      archivada: data.archivada.present ? data.archivada.value : this.archivada,
      creadaEn: data.creadaEn.present ? data.creadaEn.value : this.creadaEn,
      archivadaEn: data.archivadaEn.present
          ? data.archivadaEn.value
          : this.archivadaEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ListaFila(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('presupuestoCentavos: $presupuestoCentavos, ')
          ..write('archivada: $archivada, ')
          ..write('creadaEn: $creadaEn, ')
          ..write('archivadaEn: $archivadaEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nombre,
    presupuestoCentavos,
    archivada,
    creadaEn,
    archivadaEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ListaFila &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.presupuestoCentavos == this.presupuestoCentavos &&
          other.archivada == this.archivada &&
          other.creadaEn == this.creadaEn &&
          other.archivadaEn == this.archivadaEn);
}

class ListasCompanion extends UpdateCompanion<ListaFila> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<int?> presupuestoCentavos;
  final Value<bool> archivada;
  final Value<DateTime> creadaEn;
  final Value<DateTime?> archivadaEn;
  const ListasCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.presupuestoCentavos = const Value.absent(),
    this.archivada = const Value.absent(),
    this.creadaEn = const Value.absent(),
    this.archivadaEn = const Value.absent(),
  });
  ListasCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    this.presupuestoCentavos = const Value.absent(),
    this.archivada = const Value.absent(),
    required DateTime creadaEn,
    this.archivadaEn = const Value.absent(),
  }) : nombre = Value(nombre),
       creadaEn = Value(creadaEn);
  static Insertable<ListaFila> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<int>? presupuestoCentavos,
    Expression<bool>? archivada,
    Expression<DateTime>? creadaEn,
    Expression<DateTime>? archivadaEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (presupuestoCentavos != null)
        'presupuesto_centavos': presupuestoCentavos,
      if (archivada != null) 'archivada': archivada,
      if (creadaEn != null) 'creada_en': creadaEn,
      if (archivadaEn != null) 'archivada_en': archivadaEn,
    });
  }

  ListasCompanion copyWith({
    Value<int>? id,
    Value<String>? nombre,
    Value<int?>? presupuestoCentavos,
    Value<bool>? archivada,
    Value<DateTime>? creadaEn,
    Value<DateTime?>? archivadaEn,
  }) {
    return ListasCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      presupuestoCentavos: presupuestoCentavos ?? this.presupuestoCentavos,
      archivada: archivada ?? this.archivada,
      creadaEn: creadaEn ?? this.creadaEn,
      archivadaEn: archivadaEn ?? this.archivadaEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (presupuestoCentavos.present) {
      map['presupuesto_centavos'] = Variable<int>(presupuestoCentavos.value);
    }
    if (archivada.present) {
      map['archivada'] = Variable<bool>(archivada.value);
    }
    if (creadaEn.present) {
      map['creada_en'] = Variable<DateTime>(creadaEn.value);
    }
    if (archivadaEn.present) {
      map['archivada_en'] = Variable<DateTime>(archivadaEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ListasCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('presupuestoCentavos: $presupuestoCentavos, ')
          ..write('archivada: $archivada, ')
          ..write('creadaEn: $creadaEn, ')
          ..write('archivadaEn: $archivadaEn')
          ..write(')'))
        .toString();
  }
}

class $ItemsListaTable extends ItemsLista
    with TableInfo<$ItemsListaTable, ItemListaFila> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemsListaTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _listaIdMeta = const VerificationMeta(
    'listaId',
  );
  @override
  late final GeneratedColumn<int> listaId = GeneratedColumn<int>(
    'lista_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES listas (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _productoIdMeta = const VerificationMeta(
    'productoId',
  );
  @override
  late final GeneratedColumn<int> productoId = GeneratedColumn<int>(
    'producto_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES productos (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _nombreProductoMeta = const VerificationMeta(
    'nombreProducto',
  );
  @override
  late final GeneratedColumn<String> nombreProducto = GeneratedColumn<String>(
    'nombre_producto',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cantidadMilesimasMeta = const VerificationMeta(
    'cantidadMilesimas',
  );
  @override
  late final GeneratedColumn<int> cantidadMilesimas = GeneratedColumn<int>(
    'cantidad_milesimas',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Unidad, String> unidad =
      GeneratedColumn<String>(
        'unidad',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Unidad>($ItemsListaTable.$converterunidad);
  @override
  late final GeneratedColumnWithTypeConverter<Categoria, String> categoria =
      GeneratedColumn<String>(
        'categoria',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Categoria>($ItemsListaTable.$convertercategoria);
  static const VerificationMeta _ordenMeta = const VerificationMeta('orden');
  @override
  late final GeneratedColumn<int> orden = GeneratedColumn<int>(
    'orden',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _marcadoMeta = const VerificationMeta(
    'marcado',
  );
  @override
  late final GeneratedColumn<bool> marcado = GeneratedColumn<bool>(
    'marcado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("marcado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _agregadoEnMeta = const VerificationMeta(
    'agregadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> agregadoEn = GeneratedColumn<DateTime>(
    'agregado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costoGuardadoCentavosMeta =
      const VerificationMeta('costoGuardadoCentavos');
  @override
  late final GeneratedColumn<int> costoGuardadoCentavos = GeneratedColumn<int>(
    'costo_guardado_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tiendaGuardadaMeta = const VerificationMeta(
    'tiendaGuardada',
  );
  @override
  late final GeneratedColumn<String> tiendaGuardada = GeneratedColumn<String>(
    'tienda_guardada',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    listaId,
    productoId,
    nombreProducto,
    cantidadMilesimas,
    unidad,
    categoria,
    orden,
    marcado,
    agregadoEn,
    costoGuardadoCentavos,
    tiendaGuardada,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'items_lista';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemListaFila> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('lista_id')) {
      context.handle(
        _listaIdMeta,
        listaId.isAcceptableOrUnknown(data['lista_id']!, _listaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_listaIdMeta);
    }
    if (data.containsKey('producto_id')) {
      context.handle(
        _productoIdMeta,
        productoId.isAcceptableOrUnknown(data['producto_id']!, _productoIdMeta),
      );
    }
    if (data.containsKey('nombre_producto')) {
      context.handle(
        _nombreProductoMeta,
        nombreProducto.isAcceptableOrUnknown(
          data['nombre_producto']!,
          _nombreProductoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nombreProductoMeta);
    }
    if (data.containsKey('cantidad_milesimas')) {
      context.handle(
        _cantidadMilesimasMeta,
        cantidadMilesimas.isAcceptableOrUnknown(
          data['cantidad_milesimas']!,
          _cantidadMilesimasMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cantidadMilesimasMeta);
    }
    if (data.containsKey('orden')) {
      context.handle(
        _ordenMeta,
        orden.isAcceptableOrUnknown(data['orden']!, _ordenMeta),
      );
    } else if (isInserting) {
      context.missing(_ordenMeta);
    }
    if (data.containsKey('marcado')) {
      context.handle(
        _marcadoMeta,
        marcado.isAcceptableOrUnknown(data['marcado']!, _marcadoMeta),
      );
    }
    if (data.containsKey('agregado_en')) {
      context.handle(
        _agregadoEnMeta,
        agregadoEn.isAcceptableOrUnknown(data['agregado_en']!, _agregadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_agregadoEnMeta);
    }
    if (data.containsKey('costo_guardado_centavos')) {
      context.handle(
        _costoGuardadoCentavosMeta,
        costoGuardadoCentavos.isAcceptableOrUnknown(
          data['costo_guardado_centavos']!,
          _costoGuardadoCentavosMeta,
        ),
      );
    }
    if (data.containsKey('tienda_guardada')) {
      context.handle(
        _tiendaGuardadaMeta,
        tiendaGuardada.isAcceptableOrUnknown(
          data['tienda_guardada']!,
          _tiendaGuardadaMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ItemListaFila map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemListaFila(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      listaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lista_id'],
      )!,
      productoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}producto_id'],
      ),
      nombreProducto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre_producto'],
      )!,
      cantidadMilesimas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cantidad_milesimas'],
      )!,
      unidad: $ItemsListaTable.$converterunidad.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}unidad'],
        )!,
      ),
      categoria: $ItemsListaTable.$convertercategoria.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}categoria'],
        )!,
      ),
      orden: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}orden'],
      )!,
      marcado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}marcado'],
      )!,
      agregadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}agregado_en'],
      )!,
      costoGuardadoCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}costo_guardado_centavos'],
      ),
      tiendaGuardada: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tienda_guardada'],
      ),
    );
  }

  @override
  $ItemsListaTable createAlias(String alias) {
    return $ItemsListaTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Unidad, String, String> $converterunidad =
      const EnumNameConverter<Unidad>(Unidad.values);
  static JsonTypeConverter2<Categoria, String, String> $convertercategoria =
      const EnumNameConverter<Categoria>(Categoria.values);
}

class ItemListaFila extends DataClass implements Insertable<ItemListaFila> {
  final int id;
  final int listaId;

  /// Nulo si el producto se borró del catálogo y la lista está archivada (RN-37).
  final int? productoId;

  /// Copia del nombre para el historial (RN-37).
  final String nombreProducto;
  final int cantidadMilesimas;
  final Unidad unidad;
  final Categoria categoria;
  final int orden;
  final bool marcado;
  final DateTime agregadoEn;

  /// RN-15: costo y tienda guardados al terminar la compra. Una lista
  /// archivada muestra estos montos, no los de los precios de hoy.
  final int? costoGuardadoCentavos;
  final String? tiendaGuardada;
  const ItemListaFila({
    required this.id,
    required this.listaId,
    this.productoId,
    required this.nombreProducto,
    required this.cantidadMilesimas,
    required this.unidad,
    required this.categoria,
    required this.orden,
    required this.marcado,
    required this.agregadoEn,
    this.costoGuardadoCentavos,
    this.tiendaGuardada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['lista_id'] = Variable<int>(listaId);
    if (!nullToAbsent || productoId != null) {
      map['producto_id'] = Variable<int>(productoId);
    }
    map['nombre_producto'] = Variable<String>(nombreProducto);
    map['cantidad_milesimas'] = Variable<int>(cantidadMilesimas);
    {
      map['unidad'] = Variable<String>(
        $ItemsListaTable.$converterunidad.toSql(unidad),
      );
    }
    {
      map['categoria'] = Variable<String>(
        $ItemsListaTable.$convertercategoria.toSql(categoria),
      );
    }
    map['orden'] = Variable<int>(orden);
    map['marcado'] = Variable<bool>(marcado);
    map['agregado_en'] = Variable<DateTime>(agregadoEn);
    if (!nullToAbsent || costoGuardadoCentavos != null) {
      map['costo_guardado_centavos'] = Variable<int>(costoGuardadoCentavos);
    }
    if (!nullToAbsent || tiendaGuardada != null) {
      map['tienda_guardada'] = Variable<String>(tiendaGuardada);
    }
    return map;
  }

  ItemsListaCompanion toCompanion(bool nullToAbsent) {
    return ItemsListaCompanion(
      id: Value(id),
      listaId: Value(listaId),
      productoId: productoId == null && nullToAbsent
          ? const Value.absent()
          : Value(productoId),
      nombreProducto: Value(nombreProducto),
      cantidadMilesimas: Value(cantidadMilesimas),
      unidad: Value(unidad),
      categoria: Value(categoria),
      orden: Value(orden),
      marcado: Value(marcado),
      agregadoEn: Value(agregadoEn),
      costoGuardadoCentavos: costoGuardadoCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(costoGuardadoCentavos),
      tiendaGuardada: tiendaGuardada == null && nullToAbsent
          ? const Value.absent()
          : Value(tiendaGuardada),
    );
  }

  factory ItemListaFila.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemListaFila(
      id: serializer.fromJson<int>(json['id']),
      listaId: serializer.fromJson<int>(json['listaId']),
      productoId: serializer.fromJson<int?>(json['productoId']),
      nombreProducto: serializer.fromJson<String>(json['nombreProducto']),
      cantidadMilesimas: serializer.fromJson<int>(json['cantidadMilesimas']),
      unidad: $ItemsListaTable.$converterunidad.fromJson(
        serializer.fromJson<String>(json['unidad']),
      ),
      categoria: $ItemsListaTable.$convertercategoria.fromJson(
        serializer.fromJson<String>(json['categoria']),
      ),
      orden: serializer.fromJson<int>(json['orden']),
      marcado: serializer.fromJson<bool>(json['marcado']),
      agregadoEn: serializer.fromJson<DateTime>(json['agregadoEn']),
      costoGuardadoCentavos: serializer.fromJson<int?>(
        json['costoGuardadoCentavos'],
      ),
      tiendaGuardada: serializer.fromJson<String?>(json['tiendaGuardada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'listaId': serializer.toJson<int>(listaId),
      'productoId': serializer.toJson<int?>(productoId),
      'nombreProducto': serializer.toJson<String>(nombreProducto),
      'cantidadMilesimas': serializer.toJson<int>(cantidadMilesimas),
      'unidad': serializer.toJson<String>(
        $ItemsListaTable.$converterunidad.toJson(unidad),
      ),
      'categoria': serializer.toJson<String>(
        $ItemsListaTable.$convertercategoria.toJson(categoria),
      ),
      'orden': serializer.toJson<int>(orden),
      'marcado': serializer.toJson<bool>(marcado),
      'agregadoEn': serializer.toJson<DateTime>(agregadoEn),
      'costoGuardadoCentavos': serializer.toJson<int?>(costoGuardadoCentavos),
      'tiendaGuardada': serializer.toJson<String?>(tiendaGuardada),
    };
  }

  ItemListaFila copyWith({
    int? id,
    int? listaId,
    Value<int?> productoId = const Value.absent(),
    String? nombreProducto,
    int? cantidadMilesimas,
    Unidad? unidad,
    Categoria? categoria,
    int? orden,
    bool? marcado,
    DateTime? agregadoEn,
    Value<int?> costoGuardadoCentavos = const Value.absent(),
    Value<String?> tiendaGuardada = const Value.absent(),
  }) => ItemListaFila(
    id: id ?? this.id,
    listaId: listaId ?? this.listaId,
    productoId: productoId.present ? productoId.value : this.productoId,
    nombreProducto: nombreProducto ?? this.nombreProducto,
    cantidadMilesimas: cantidadMilesimas ?? this.cantidadMilesimas,
    unidad: unidad ?? this.unidad,
    categoria: categoria ?? this.categoria,
    orden: orden ?? this.orden,
    marcado: marcado ?? this.marcado,
    agregadoEn: agregadoEn ?? this.agregadoEn,
    costoGuardadoCentavos: costoGuardadoCentavos.present
        ? costoGuardadoCentavos.value
        : this.costoGuardadoCentavos,
    tiendaGuardada: tiendaGuardada.present
        ? tiendaGuardada.value
        : this.tiendaGuardada,
  );
  ItemListaFila copyWithCompanion(ItemsListaCompanion data) {
    return ItemListaFila(
      id: data.id.present ? data.id.value : this.id,
      listaId: data.listaId.present ? data.listaId.value : this.listaId,
      productoId: data.productoId.present
          ? data.productoId.value
          : this.productoId,
      nombreProducto: data.nombreProducto.present
          ? data.nombreProducto.value
          : this.nombreProducto,
      cantidadMilesimas: data.cantidadMilesimas.present
          ? data.cantidadMilesimas.value
          : this.cantidadMilesimas,
      unidad: data.unidad.present ? data.unidad.value : this.unidad,
      categoria: data.categoria.present ? data.categoria.value : this.categoria,
      orden: data.orden.present ? data.orden.value : this.orden,
      marcado: data.marcado.present ? data.marcado.value : this.marcado,
      agregadoEn: data.agregadoEn.present
          ? data.agregadoEn.value
          : this.agregadoEn,
      costoGuardadoCentavos: data.costoGuardadoCentavos.present
          ? data.costoGuardadoCentavos.value
          : this.costoGuardadoCentavos,
      tiendaGuardada: data.tiendaGuardada.present
          ? data.tiendaGuardada.value
          : this.tiendaGuardada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemListaFila(')
          ..write('id: $id, ')
          ..write('listaId: $listaId, ')
          ..write('productoId: $productoId, ')
          ..write('nombreProducto: $nombreProducto, ')
          ..write('cantidadMilesimas: $cantidadMilesimas, ')
          ..write('unidad: $unidad, ')
          ..write('categoria: $categoria, ')
          ..write('orden: $orden, ')
          ..write('marcado: $marcado, ')
          ..write('agregadoEn: $agregadoEn, ')
          ..write('costoGuardadoCentavos: $costoGuardadoCentavos, ')
          ..write('tiendaGuardada: $tiendaGuardada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    listaId,
    productoId,
    nombreProducto,
    cantidadMilesimas,
    unidad,
    categoria,
    orden,
    marcado,
    agregadoEn,
    costoGuardadoCentavos,
    tiendaGuardada,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemListaFila &&
          other.id == this.id &&
          other.listaId == this.listaId &&
          other.productoId == this.productoId &&
          other.nombreProducto == this.nombreProducto &&
          other.cantidadMilesimas == this.cantidadMilesimas &&
          other.unidad == this.unidad &&
          other.categoria == this.categoria &&
          other.orden == this.orden &&
          other.marcado == this.marcado &&
          other.agregadoEn == this.agregadoEn &&
          other.costoGuardadoCentavos == this.costoGuardadoCentavos &&
          other.tiendaGuardada == this.tiendaGuardada);
}

class ItemsListaCompanion extends UpdateCompanion<ItemListaFila> {
  final Value<int> id;
  final Value<int> listaId;
  final Value<int?> productoId;
  final Value<String> nombreProducto;
  final Value<int> cantidadMilesimas;
  final Value<Unidad> unidad;
  final Value<Categoria> categoria;
  final Value<int> orden;
  final Value<bool> marcado;
  final Value<DateTime> agregadoEn;
  final Value<int?> costoGuardadoCentavos;
  final Value<String?> tiendaGuardada;
  const ItemsListaCompanion({
    this.id = const Value.absent(),
    this.listaId = const Value.absent(),
    this.productoId = const Value.absent(),
    this.nombreProducto = const Value.absent(),
    this.cantidadMilesimas = const Value.absent(),
    this.unidad = const Value.absent(),
    this.categoria = const Value.absent(),
    this.orden = const Value.absent(),
    this.marcado = const Value.absent(),
    this.agregadoEn = const Value.absent(),
    this.costoGuardadoCentavos = const Value.absent(),
    this.tiendaGuardada = const Value.absent(),
  });
  ItemsListaCompanion.insert({
    this.id = const Value.absent(),
    required int listaId,
    this.productoId = const Value.absent(),
    required String nombreProducto,
    required int cantidadMilesimas,
    required Unidad unidad,
    required Categoria categoria,
    required int orden,
    this.marcado = const Value.absent(),
    required DateTime agregadoEn,
    this.costoGuardadoCentavos = const Value.absent(),
    this.tiendaGuardada = const Value.absent(),
  }) : listaId = Value(listaId),
       nombreProducto = Value(nombreProducto),
       cantidadMilesimas = Value(cantidadMilesimas),
       unidad = Value(unidad),
       categoria = Value(categoria),
       orden = Value(orden),
       agregadoEn = Value(agregadoEn);
  static Insertable<ItemListaFila> custom({
    Expression<int>? id,
    Expression<int>? listaId,
    Expression<int>? productoId,
    Expression<String>? nombreProducto,
    Expression<int>? cantidadMilesimas,
    Expression<String>? unidad,
    Expression<String>? categoria,
    Expression<int>? orden,
    Expression<bool>? marcado,
    Expression<DateTime>? agregadoEn,
    Expression<int>? costoGuardadoCentavos,
    Expression<String>? tiendaGuardada,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (listaId != null) 'lista_id': listaId,
      if (productoId != null) 'producto_id': productoId,
      if (nombreProducto != null) 'nombre_producto': nombreProducto,
      if (cantidadMilesimas != null) 'cantidad_milesimas': cantidadMilesimas,
      if (unidad != null) 'unidad': unidad,
      if (categoria != null) 'categoria': categoria,
      if (orden != null) 'orden': orden,
      if (marcado != null) 'marcado': marcado,
      if (agregadoEn != null) 'agregado_en': agregadoEn,
      if (costoGuardadoCentavos != null)
        'costo_guardado_centavos': costoGuardadoCentavos,
      if (tiendaGuardada != null) 'tienda_guardada': tiendaGuardada,
    });
  }

  ItemsListaCompanion copyWith({
    Value<int>? id,
    Value<int>? listaId,
    Value<int?>? productoId,
    Value<String>? nombreProducto,
    Value<int>? cantidadMilesimas,
    Value<Unidad>? unidad,
    Value<Categoria>? categoria,
    Value<int>? orden,
    Value<bool>? marcado,
    Value<DateTime>? agregadoEn,
    Value<int?>? costoGuardadoCentavos,
    Value<String?>? tiendaGuardada,
  }) {
    return ItemsListaCompanion(
      id: id ?? this.id,
      listaId: listaId ?? this.listaId,
      productoId: productoId ?? this.productoId,
      nombreProducto: nombreProducto ?? this.nombreProducto,
      cantidadMilesimas: cantidadMilesimas ?? this.cantidadMilesimas,
      unidad: unidad ?? this.unidad,
      categoria: categoria ?? this.categoria,
      orden: orden ?? this.orden,
      marcado: marcado ?? this.marcado,
      agregadoEn: agregadoEn ?? this.agregadoEn,
      costoGuardadoCentavos:
          costoGuardadoCentavos ?? this.costoGuardadoCentavos,
      tiendaGuardada: tiendaGuardada ?? this.tiendaGuardada,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (listaId.present) {
      map['lista_id'] = Variable<int>(listaId.value);
    }
    if (productoId.present) {
      map['producto_id'] = Variable<int>(productoId.value);
    }
    if (nombreProducto.present) {
      map['nombre_producto'] = Variable<String>(nombreProducto.value);
    }
    if (cantidadMilesimas.present) {
      map['cantidad_milesimas'] = Variable<int>(cantidadMilesimas.value);
    }
    if (unidad.present) {
      map['unidad'] = Variable<String>(
        $ItemsListaTable.$converterunidad.toSql(unidad.value),
      );
    }
    if (categoria.present) {
      map['categoria'] = Variable<String>(
        $ItemsListaTable.$convertercategoria.toSql(categoria.value),
      );
    }
    if (orden.present) {
      map['orden'] = Variable<int>(orden.value);
    }
    if (marcado.present) {
      map['marcado'] = Variable<bool>(marcado.value);
    }
    if (agregadoEn.present) {
      map['agregado_en'] = Variable<DateTime>(agregadoEn.value);
    }
    if (costoGuardadoCentavos.present) {
      map['costo_guardado_centavos'] = Variable<int>(
        costoGuardadoCentavos.value,
      );
    }
    if (tiendaGuardada.present) {
      map['tienda_guardada'] = Variable<String>(tiendaGuardada.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemsListaCompanion(')
          ..write('id: $id, ')
          ..write('listaId: $listaId, ')
          ..write('productoId: $productoId, ')
          ..write('nombreProducto: $nombreProducto, ')
          ..write('cantidadMilesimas: $cantidadMilesimas, ')
          ..write('unidad: $unidad, ')
          ..write('categoria: $categoria, ')
          ..write('orden: $orden, ')
          ..write('marcado: $marcado, ')
          ..write('agregadoEn: $agregadoEn, ')
          ..write('costoGuardadoCentavos: $costoGuardadoCentavos, ')
          ..write('tiendaGuardada: $tiendaGuardada')
          ..write(')'))
        .toString();
  }
}

class $ResumenesCompraTable extends ResumenesCompra
    with TableInfo<$ResumenesCompraTable, ResumenCompraFila> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ResumenesCompraTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nombreListaMeta = const VerificationMeta(
    'nombreLista',
  );
  @override
  late final GeneratedColumn<String> nombreLista = GeneratedColumn<String>(
    'nombre_lista',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gastadoCentavosMeta = const VerificationMeta(
    'gastadoCentavos',
  );
  @override
  late final GeneratedColumn<int> gastadoCentavos = GeneratedColumn<int>(
    'gastado_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _presupuestoCentavosMeta =
      const VerificationMeta('presupuestoCentavos');
  @override
  late final GeneratedColumn<int> presupuestoCentavos = GeneratedColumn<int>(
    'presupuesto_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nombreLista,
    gastadoCentavos,
    presupuestoCentavos,
    fecha,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'resumenes_compra';
  @override
  VerificationContext validateIntegrity(
    Insertable<ResumenCompraFila> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre_lista')) {
      context.handle(
        _nombreListaMeta,
        nombreLista.isAcceptableOrUnknown(
          data['nombre_lista']!,
          _nombreListaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nombreListaMeta);
    }
    if (data.containsKey('gastado_centavos')) {
      context.handle(
        _gastadoCentavosMeta,
        gastadoCentavos.isAcceptableOrUnknown(
          data['gastado_centavos']!,
          _gastadoCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_gastadoCentavosMeta);
    }
    if (data.containsKey('presupuesto_centavos')) {
      context.handle(
        _presupuestoCentavosMeta,
        presupuestoCentavos.isAcceptableOrUnknown(
          data['presupuesto_centavos']!,
          _presupuestoCentavosMeta,
        ),
      );
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ResumenCompraFila map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ResumenCompraFila(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombreLista: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre_lista'],
      )!,
      gastadoCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gastado_centavos'],
      )!,
      presupuestoCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}presupuesto_centavos'],
      ),
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      )!,
    );
  }

  @override
  $ResumenesCompraTable createAlias(String alias) {
    return $ResumenesCompraTable(attachedDatabase, alias);
  }
}

class ResumenCompraFila extends DataClass
    implements Insertable<ResumenCompraFila> {
  final int id;
  final String nombreLista;
  final int gastadoCentavos;
  final int? presupuestoCentavos;
  final DateTime fecha;
  const ResumenCompraFila({
    required this.id,
    required this.nombreLista,
    required this.gastadoCentavos,
    this.presupuestoCentavos,
    required this.fecha,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre_lista'] = Variable<String>(nombreLista);
    map['gastado_centavos'] = Variable<int>(gastadoCentavos);
    if (!nullToAbsent || presupuestoCentavos != null) {
      map['presupuesto_centavos'] = Variable<int>(presupuestoCentavos);
    }
    map['fecha'] = Variable<DateTime>(fecha);
    return map;
  }

  ResumenesCompraCompanion toCompanion(bool nullToAbsent) {
    return ResumenesCompraCompanion(
      id: Value(id),
      nombreLista: Value(nombreLista),
      gastadoCentavos: Value(gastadoCentavos),
      presupuestoCentavos: presupuestoCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(presupuestoCentavos),
      fecha: Value(fecha),
    );
  }

  factory ResumenCompraFila.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ResumenCompraFila(
      id: serializer.fromJson<int>(json['id']),
      nombreLista: serializer.fromJson<String>(json['nombreLista']),
      gastadoCentavos: serializer.fromJson<int>(json['gastadoCentavos']),
      presupuestoCentavos: serializer.fromJson<int?>(
        json['presupuestoCentavos'],
      ),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombreLista': serializer.toJson<String>(nombreLista),
      'gastadoCentavos': serializer.toJson<int>(gastadoCentavos),
      'presupuestoCentavos': serializer.toJson<int?>(presupuestoCentavos),
      'fecha': serializer.toJson<DateTime>(fecha),
    };
  }

  ResumenCompraFila copyWith({
    int? id,
    String? nombreLista,
    int? gastadoCentavos,
    Value<int?> presupuestoCentavos = const Value.absent(),
    DateTime? fecha,
  }) => ResumenCompraFila(
    id: id ?? this.id,
    nombreLista: nombreLista ?? this.nombreLista,
    gastadoCentavos: gastadoCentavos ?? this.gastadoCentavos,
    presupuestoCentavos: presupuestoCentavos.present
        ? presupuestoCentavos.value
        : this.presupuestoCentavos,
    fecha: fecha ?? this.fecha,
  );
  ResumenCompraFila copyWithCompanion(ResumenesCompraCompanion data) {
    return ResumenCompraFila(
      id: data.id.present ? data.id.value : this.id,
      nombreLista: data.nombreLista.present
          ? data.nombreLista.value
          : this.nombreLista,
      gastadoCentavos: data.gastadoCentavos.present
          ? data.gastadoCentavos.value
          : this.gastadoCentavos,
      presupuestoCentavos: data.presupuestoCentavos.present
          ? data.presupuestoCentavos.value
          : this.presupuestoCentavos,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ResumenCompraFila(')
          ..write('id: $id, ')
          ..write('nombreLista: $nombreLista, ')
          ..write('gastadoCentavos: $gastadoCentavos, ')
          ..write('presupuestoCentavos: $presupuestoCentavos, ')
          ..write('fecha: $fecha')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, nombreLista, gastadoCentavos, presupuestoCentavos, fecha);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ResumenCompraFila &&
          other.id == this.id &&
          other.nombreLista == this.nombreLista &&
          other.gastadoCentavos == this.gastadoCentavos &&
          other.presupuestoCentavos == this.presupuestoCentavos &&
          other.fecha == this.fecha);
}

class ResumenesCompraCompanion extends UpdateCompanion<ResumenCompraFila> {
  final Value<int> id;
  final Value<String> nombreLista;
  final Value<int> gastadoCentavos;
  final Value<int?> presupuestoCentavos;
  final Value<DateTime> fecha;
  const ResumenesCompraCompanion({
    this.id = const Value.absent(),
    this.nombreLista = const Value.absent(),
    this.gastadoCentavos = const Value.absent(),
    this.presupuestoCentavos = const Value.absent(),
    this.fecha = const Value.absent(),
  });
  ResumenesCompraCompanion.insert({
    this.id = const Value.absent(),
    required String nombreLista,
    required int gastadoCentavos,
    this.presupuestoCentavos = const Value.absent(),
    required DateTime fecha,
  }) : nombreLista = Value(nombreLista),
       gastadoCentavos = Value(gastadoCentavos),
       fecha = Value(fecha);
  static Insertable<ResumenCompraFila> custom({
    Expression<int>? id,
    Expression<String>? nombreLista,
    Expression<int>? gastadoCentavos,
    Expression<int>? presupuestoCentavos,
    Expression<DateTime>? fecha,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombreLista != null) 'nombre_lista': nombreLista,
      if (gastadoCentavos != null) 'gastado_centavos': gastadoCentavos,
      if (presupuestoCentavos != null)
        'presupuesto_centavos': presupuestoCentavos,
      if (fecha != null) 'fecha': fecha,
    });
  }

  ResumenesCompraCompanion copyWith({
    Value<int>? id,
    Value<String>? nombreLista,
    Value<int>? gastadoCentavos,
    Value<int?>? presupuestoCentavos,
    Value<DateTime>? fecha,
  }) {
    return ResumenesCompraCompanion(
      id: id ?? this.id,
      nombreLista: nombreLista ?? this.nombreLista,
      gastadoCentavos: gastadoCentavos ?? this.gastadoCentavos,
      presupuestoCentavos: presupuestoCentavos ?? this.presupuestoCentavos,
      fecha: fecha ?? this.fecha,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombreLista.present) {
      map['nombre_lista'] = Variable<String>(nombreLista.value);
    }
    if (gastadoCentavos.present) {
      map['gastado_centavos'] = Variable<int>(gastadoCentavos.value);
    }
    if (presupuestoCentavos.present) {
      map['presupuesto_centavos'] = Variable<int>(presupuestoCentavos.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ResumenesCompraCompanion(')
          ..write('id: $id, ')
          ..write('nombreLista: $nombreLista, ')
          ..write('gastadoCentavos: $gastadoCentavos, ')
          ..write('presupuestoCentavos: $presupuestoCentavos, ')
          ..write('fecha: $fecha')
          ..write(')'))
        .toString();
  }
}

abstract class _$BaseDatos extends GeneratedDatabase {
  _$BaseDatos(QueryExecutor e) : super(e);
  $BaseDatosManager get managers => $BaseDatosManager(this);
  late final $AjustesTable ajustes = $AjustesTable(this);
  late final $TiendasTable tiendas = $TiendasTable(this);
  late final $ProductosTable productos = $ProductosTable(this);
  late final $PreciosTable precios = $PreciosTable(this);
  late final $HistorialPreciosTable historialPrecios = $HistorialPreciosTable(
    this,
  );
  late final $ListasTable listas = $ListasTable(this);
  late final $ItemsListaTable itemsLista = $ItemsListaTable(this);
  late final $ResumenesCompraTable resumenesCompra = $ResumenesCompraTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    ajustes,
    tiendas,
    productos,
    precios,
    historialPrecios,
    listas,
    itemsLista,
    resumenesCompra,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'productos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('precios', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tiendas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('precios', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'productos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('historial_precios', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tiendas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('historial_precios', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'listas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('items_lista', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'productos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('items_lista', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$AjustesTableCreateCompanionBuilder = AjustesCompanion Function({
  required String clave,
  required String valor,
  Value<int> rowid,
});
typedef $$AjustesTableUpdateCompanionBuilder = AjustesCompanion Function({
  Value<String> clave,
  Value<String> valor,
  Value<int> rowid,
});

class $$AjustesTableFilterComposer
    extends Composer<_$BaseDatos, $AjustesTable> {
  $$AjustesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AjustesTableOrderingComposer
    extends Composer<_$BaseDatos, $AjustesTable> {
  $$AjustesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AjustesTableAnnotationComposer
    extends Composer<_$BaseDatos, $AjustesTable> {
  $$AjustesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clave =>
      $composableBuilder(column: $table.clave, builder: (column) => column);

  GeneratedColumn<String> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);
}

class $$AjustesTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $AjustesTable,
          AjusteFila,
          $$AjustesTableFilterComposer,
          $$AjustesTableOrderingComposer,
          $$AjustesTableAnnotationComposer,
          $$AjustesTableCreateCompanionBuilder,
          $$AjustesTableUpdateCompanionBuilder,
          (AjusteFila, BaseReferences<_$BaseDatos, $AjustesTable, AjusteFila>),
          AjusteFila,
          PrefetchHooks Function()
        > {
  $$AjustesTableTableManager(_$BaseDatos db, $AjustesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AjustesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AjustesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AjustesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> clave = const Value.absent(),
            Value<String> valor = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AjustesCompanion(clave: clave, valor: valor, rowid: rowid),
          createCompanionCallback:
              ({
                required String clave,
                required String valor,
                Value<int> rowid = const Value.absent(),
              }) => AjustesCompanion.insert(
                clave: clave,
                valor: valor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AjustesTable, AjusteFila>(table),
                  BaseReferences<_$BaseDatos, $AjustesTable, AjusteFila>(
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

typedef $$AjustesTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $AjustesTable,
      AjusteFila,
      $$AjustesTableFilterComposer,
      $$AjustesTableOrderingComposer,
      $$AjustesTableAnnotationComposer,
      $$AjustesTableCreateCompanionBuilder,
      $$AjustesTableUpdateCompanionBuilder,
      (AjusteFila, BaseReferences<_$BaseDatos, $AjustesTable, AjusteFila>),
      AjusteFila,
      PrefetchHooks Function()
    >;
typedef $$TiendasTableCreateCompanionBuilder = TiendasCompanion Function({
  Value<int> id,
  required String nombre,
  required String nombreNormalizado,
  Value<bool> activa,
  required DateTime creadaEn,
});
typedef $$TiendasTableUpdateCompanionBuilder = TiendasCompanion Function({
  Value<int> id,
  Value<String> nombre,
  Value<String> nombreNormalizado,
  Value<bool> activa,
  Value<DateTime> creadaEn,
});

final class $$TiendasTableReferences
    extends BaseReferences<_$BaseDatos, $TiendasTable, TiendaFila> {
  $$TiendasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PreciosTable, List<PrecioFila>> _preciosRefsTable(
    _$BaseDatos db,
  ) => MultiTypedResultKey.fromTable(
    db.precios,
    aliasName: 'tiendas__id__precios__tienda_id',
  );

  $$PreciosTableProcessedTableManager get preciosRefs {
    final manager = $$PreciosTableTableManager(
      $_db,
      $_db.precios,
    ).filter((f) => f.tiendaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_preciosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$HistorialPreciosTable, List<HistorialPrecioFila>>
  _historialPreciosRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.historialPrecios,
    aliasName: 'tiendas__id__historial_precios__tienda_id',
  );

  $$HistorialPreciosTableProcessedTableManager get historialPreciosRefs {
    final manager = $$HistorialPreciosTableTableManager(
      $_db,
      $_db.historialPrecios,
    ).filter((f) => f.tiendaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _historialPreciosRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TiendasTableFilterComposer
    extends Composer<_$BaseDatos, $TiendasTable> {
  $$TiendasTableFilterComposer({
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

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombreNormalizado => $composableBuilder(
    column: $table.nombreNormalizado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get activa => $composableBuilder(
    column: $table.activa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadaEn => $composableBuilder(
    column: $table.creadaEn,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> preciosRefs(
    Expression<bool> Function($$PreciosTableFilterComposer f) f,
  ) {
    final $$PreciosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.precios,
      getReferencedColumn: (t) => t.tiendaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PreciosTableFilterComposer(
            $db: $db,
            $table: $db.precios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> historialPreciosRefs(
    Expression<bool> Function($$HistorialPreciosTableFilterComposer f) f,
  ) {
    final $$HistorialPreciosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.historialPrecios,
      getReferencedColumn: (t) => t.tiendaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HistorialPreciosTableFilterComposer(
            $db: $db,
            $table: $db.historialPrecios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TiendasTableOrderingComposer
    extends Composer<_$BaseDatos, $TiendasTable> {
  $$TiendasTableOrderingComposer({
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

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombreNormalizado => $composableBuilder(
    column: $table.nombreNormalizado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get activa => $composableBuilder(
    column: $table.activa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadaEn => $composableBuilder(
    column: $table.creadaEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TiendasTableAnnotationComposer
    extends Composer<_$BaseDatos, $TiendasTable> {
  $$TiendasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get nombreNormalizado => $composableBuilder(
    column: $table.nombreNormalizado,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get activa =>
      $composableBuilder(column: $table.activa, builder: (column) => column);

  GeneratedColumn<DateTime> get creadaEn =>
      $composableBuilder(column: $table.creadaEn, builder: (column) => column);

  Expression<T> preciosRefs<T extends Object>(
    Expression<T> Function($$PreciosTableAnnotationComposer a) f,
  ) {
    final $$PreciosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.precios,
      getReferencedColumn: (t) => t.tiendaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PreciosTableAnnotationComposer(
            $db: $db,
            $table: $db.precios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> historialPreciosRefs<T extends Object>(
    Expression<T> Function($$HistorialPreciosTableAnnotationComposer a) f,
  ) {
    final $$HistorialPreciosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.historialPrecios,
      getReferencedColumn: (t) => t.tiendaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HistorialPreciosTableAnnotationComposer(
            $db: $db,
            $table: $db.historialPrecios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TiendasTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $TiendasTable,
          TiendaFila,
          $$TiendasTableFilterComposer,
          $$TiendasTableOrderingComposer,
          $$TiendasTableAnnotationComposer,
          $$TiendasTableCreateCompanionBuilder,
          $$TiendasTableUpdateCompanionBuilder,
          (TiendaFila, $$TiendasTableReferences),
          TiendaFila,
          PrefetchHooks Function({bool preciosRefs, bool historialPreciosRefs})
        > {
  $$TiendasTableTableManager(_$BaseDatos db, $TiendasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TiendasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TiendasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TiendasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> nombreNormalizado = const Value.absent(),
                Value<bool> activa = const Value.absent(),
                Value<DateTime> creadaEn = const Value.absent(),
              }) => TiendasCompanion(
                id: id,
                nombre: nombre,
                nombreNormalizado: nombreNormalizado,
                activa: activa,
                creadaEn: creadaEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nombre,
                required String nombreNormalizado,
                Value<bool> activa = const Value.absent(),
                required DateTime creadaEn,
              }) => TiendasCompanion.insert(
                id: id,
                nombre: nombre,
                nombreNormalizado: nombreNormalizado,
                activa: activa,
                creadaEn: creadaEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TiendasTable, TiendaFila>(table),
                  $$TiendasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({preciosRefs = false, historialPreciosRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (preciosRefs) db.precios,
                    if (historialPreciosRefs) db.historialPrecios,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (preciosRefs)
                        await $_getPrefetchedDataByColumns<
                          TiendaFila,
                          $TiendasTable,
                          PrecioFila,
                          $PreciosTable
                        >(
                          currentTable: table,
                          referencedTable: $$TiendasTableReferences
                              ._preciosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TiendasTableReferences(
                                db,
                                table,
                                p0,
                              ).preciosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'tienda_id',
                          typedResults: items,
                        ),
                      if (historialPreciosRefs)
                        await $_getPrefetchedDataByColumns<
                          TiendaFila,
                          $TiendasTable,
                          HistorialPrecioFila,
                          $HistorialPreciosTable
                        >(
                          currentTable: table,
                          referencedTable: $$TiendasTableReferences
                              ._historialPreciosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TiendasTableReferences(
                                db,
                                table,
                                p0,
                              ).historialPreciosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'tienda_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TiendasTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $TiendasTable,
      TiendaFila,
      $$TiendasTableFilterComposer,
      $$TiendasTableOrderingComposer,
      $$TiendasTableAnnotationComposer,
      $$TiendasTableCreateCompanionBuilder,
      $$TiendasTableUpdateCompanionBuilder,
      (TiendaFila, $$TiendasTableReferences),
      TiendaFila,
      PrefetchHooks Function({bool preciosRefs, bool historialPreciosRefs})
    >;
typedef $$ProductosTableCreateCompanionBuilder = ProductosCompanion Function({
  Value<int> id,
  required String nombre,
  required String nombreNormalizado,
  required Categoria categoria,
  required Unidad unidadDefecto,
  Value<int> presentacionMilesimas,
  required DateTime creadoEn,
});
typedef $$ProductosTableUpdateCompanionBuilder = ProductosCompanion Function({
  Value<int> id,
  Value<String> nombre,
  Value<String> nombreNormalizado,
  Value<Categoria> categoria,
  Value<Unidad> unidadDefecto,
  Value<int> presentacionMilesimas,
  Value<DateTime> creadoEn,
});

final class $$ProductosTableReferences
    extends BaseReferences<_$BaseDatos, $ProductosTable, ProductoFila> {
  $$ProductosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PreciosTable, List<PrecioFila>> _preciosRefsTable(
    _$BaseDatos db,
  ) => MultiTypedResultKey.fromTable(
    db.precios,
    aliasName: 'productos__id__precios__producto_id',
  );

  $$PreciosTableProcessedTableManager get preciosRefs {
    final manager = $$PreciosTableTableManager(
      $_db,
      $_db.precios,
    ).filter((f) => f.productoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_preciosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$HistorialPreciosTable, List<HistorialPrecioFila>>
  _historialPreciosRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.historialPrecios,
    aliasName: 'productos__id__historial_precios__producto_id',
  );

  $$HistorialPreciosTableProcessedTableManager get historialPreciosRefs {
    final manager = $$HistorialPreciosTableTableManager(
      $_db,
      $_db.historialPrecios,
    ).filter((f) => f.productoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _historialPreciosRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ItemsListaTable, List<ItemListaFila>>
  _itemsListaRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.itemsLista,
    aliasName: 'productos__id__items_lista__producto_id',
  );

  $$ItemsListaTableProcessedTableManager get itemsListaRefs {
    final manager = $$ItemsListaTableTableManager(
      $_db,
      $_db.itemsLista,
    ).filter((f) => f.productoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_itemsListaRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProductosTableFilterComposer
    extends Composer<_$BaseDatos, $ProductosTable> {
  $$ProductosTableFilterComposer({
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

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombreNormalizado => $composableBuilder(
    column: $table.nombreNormalizado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Categoria, Categoria, String> get categoria =>
      $composableBuilder(
        column: $table.categoria,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Unidad, Unidad, String> get unidadDefecto =>
      $composableBuilder(
        column: $table.unidadDefecto,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get presentacionMilesimas => $composableBuilder(
    column: $table.presentacionMilesimas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> preciosRefs(
    Expression<bool> Function($$PreciosTableFilterComposer f) f,
  ) {
    final $$PreciosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.precios,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PreciosTableFilterComposer(
            $db: $db,
            $table: $db.precios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> historialPreciosRefs(
    Expression<bool> Function($$HistorialPreciosTableFilterComposer f) f,
  ) {
    final $$HistorialPreciosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.historialPrecios,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HistorialPreciosTableFilterComposer(
            $db: $db,
            $table: $db.historialPrecios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> itemsListaRefs(
    Expression<bool> Function($$ItemsListaTableFilterComposer f) f,
  ) {
    final $$ItemsListaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itemsLista,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsListaTableFilterComposer(
            $db: $db,
            $table: $db.itemsLista,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductosTableOrderingComposer
    extends Composer<_$BaseDatos, $ProductosTable> {
  $$ProductosTableOrderingComposer({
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

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombreNormalizado => $composableBuilder(
    column: $table.nombreNormalizado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoria => $composableBuilder(
    column: $table.categoria,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unidadDefecto => $composableBuilder(
    column: $table.unidadDefecto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get presentacionMilesimas => $composableBuilder(
    column: $table.presentacionMilesimas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductosTableAnnotationComposer
    extends Composer<_$BaseDatos, $ProductosTable> {
  $$ProductosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get nombreNormalizado => $composableBuilder(
    column: $table.nombreNormalizado,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Categoria, String> get categoria =>
      $composableBuilder(column: $table.categoria, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Unidad, String> get unidadDefecto =>
      $composableBuilder(
        column: $table.unidadDefecto,
        builder: (column) => column,
      );

  GeneratedColumn<int> get presentacionMilesimas => $composableBuilder(
    column: $table.presentacionMilesimas,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  Expression<T> preciosRefs<T extends Object>(
    Expression<T> Function($$PreciosTableAnnotationComposer a) f,
  ) {
    final $$PreciosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.precios,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PreciosTableAnnotationComposer(
            $db: $db,
            $table: $db.precios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> historialPreciosRefs<T extends Object>(
    Expression<T> Function($$HistorialPreciosTableAnnotationComposer a) f,
  ) {
    final $$HistorialPreciosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.historialPrecios,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HistorialPreciosTableAnnotationComposer(
            $db: $db,
            $table: $db.historialPrecios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> itemsListaRefs<T extends Object>(
    Expression<T> Function($$ItemsListaTableAnnotationComposer a) f,
  ) {
    final $$ItemsListaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itemsLista,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsListaTableAnnotationComposer(
            $db: $db,
            $table: $db.itemsLista,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductosTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $ProductosTable,
          ProductoFila,
          $$ProductosTableFilterComposer,
          $$ProductosTableOrderingComposer,
          $$ProductosTableAnnotationComposer,
          $$ProductosTableCreateCompanionBuilder,
          $$ProductosTableUpdateCompanionBuilder,
          (ProductoFila, $$ProductosTableReferences),
          ProductoFila,
          PrefetchHooks Function({
            bool preciosRefs,
            bool historialPreciosRefs,
            bool itemsListaRefs,
          })
        > {
  $$ProductosTableTableManager(_$BaseDatos db, $ProductosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> nombreNormalizado = const Value.absent(),
                Value<Categoria> categoria = const Value.absent(),
                Value<Unidad> unidadDefecto = const Value.absent(),
                Value<int> presentacionMilesimas = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
              }) => ProductosCompanion(
                id: id,
                nombre: nombre,
                nombreNormalizado: nombreNormalizado,
                categoria: categoria,
                unidadDefecto: unidadDefecto,
                presentacionMilesimas: presentacionMilesimas,
                creadoEn: creadoEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nombre,
                required String nombreNormalizado,
                required Categoria categoria,
                required Unidad unidadDefecto,
                Value<int> presentacionMilesimas = const Value.absent(),
                required DateTime creadoEn,
              }) => ProductosCompanion.insert(
                id: id,
                nombre: nombre,
                nombreNormalizado: nombreNormalizado,
                categoria: categoria,
                unidadDefecto: unidadDefecto,
                presentacionMilesimas: presentacionMilesimas,
                creadoEn: creadoEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductosTable, ProductoFila>(table),
                  $$ProductosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                preciosRefs = false,
                historialPreciosRefs = false,
                itemsListaRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (preciosRefs) db.precios,
                    if (historialPreciosRefs) db.historialPrecios,
                    if (itemsListaRefs) db.itemsLista,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (preciosRefs)
                        await $_getPrefetchedDataByColumns<
                          ProductoFila,
                          $ProductosTable,
                          PrecioFila,
                          $PreciosTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductosTableReferences
                              ._preciosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductosTableReferences(
                                db,
                                table,
                                p0,
                              ).preciosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'producto_id',
                          typedResults: items,
                        ),
                      if (historialPreciosRefs)
                        await $_getPrefetchedDataByColumns<
                          ProductoFila,
                          $ProductosTable,
                          HistorialPrecioFila,
                          $HistorialPreciosTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductosTableReferences
                              ._historialPreciosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductosTableReferences(
                                db,
                                table,
                                p0,
                              ).historialPreciosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'producto_id',
                          typedResults: items,
                        ),
                      if (itemsListaRefs)
                        await $_getPrefetchedDataByColumns<
                          ProductoFila,
                          $ProductosTable,
                          ItemListaFila,
                          $ItemsListaTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductosTableReferences
                              ._itemsListaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductosTableReferences(
                                db,
                                table,
                                p0,
                              ).itemsListaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'producto_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProductosTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $ProductosTable,
      ProductoFila,
      $$ProductosTableFilterComposer,
      $$ProductosTableOrderingComposer,
      $$ProductosTableAnnotationComposer,
      $$ProductosTableCreateCompanionBuilder,
      $$ProductosTableUpdateCompanionBuilder,
      (ProductoFila, $$ProductosTableReferences),
      ProductoFila,
      PrefetchHooks Function({
        bool preciosRefs,
        bool historialPreciosRefs,
        bool itemsListaRefs,
      })
    >;
typedef $$PreciosTableCreateCompanionBuilder = PreciosCompanion Function({
  Value<int> id,
  required int productoId,
  required int tiendaId,
  required int montoCentavos,
  required int cantidadMilesimas,
  required Unidad unidad,
  required DateTime fecha,
});
typedef $$PreciosTableUpdateCompanionBuilder = PreciosCompanion Function({
  Value<int> id,
  Value<int> productoId,
  Value<int> tiendaId,
  Value<int> montoCentavos,
  Value<int> cantidadMilesimas,
  Value<Unidad> unidad,
  Value<DateTime> fecha,
});

final class $$PreciosTableReferences
    extends BaseReferences<_$BaseDatos, $PreciosTable, PrecioFila> {
  $$PreciosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProductosTable _productoIdTable(_$BaseDatos db) =>
      db.productos.createAlias('precios__producto_id__productos__id');

  $$ProductosTableProcessedTableManager get productoId {
    final $_column = $_itemColumn<int>('producto_id')!;

    final manager = $$ProductosTableTableManager(
      $_db,
      $_db.productos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TiendasTable _tiendaIdTable(_$BaseDatos db) =>
      db.tiendas.createAlias('precios__tienda_id__tiendas__id');

  $$TiendasTableProcessedTableManager get tiendaId {
    final $_column = $_itemColumn<int>('tienda_id')!;

    final manager = $$TiendasTableTableManager(
      $_db,
      $_db.tiendas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tiendaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PreciosTableFilterComposer
    extends Composer<_$BaseDatos, $PreciosTable> {
  $$PreciosTableFilterComposer({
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

  ColumnFilters<int> get montoCentavos => $composableBuilder(
    column: $table.montoCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cantidadMilesimas => $composableBuilder(
    column: $table.cantidadMilesimas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Unidad, Unidad, String> get unidad =>
      $composableBuilder(
        column: $table.unidad,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductosTableFilterComposer get productoId {
    final $$ProductosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductosTableFilterComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TiendasTableFilterComposer get tiendaId {
    final $$TiendasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tiendaId,
      referencedTable: $db.tiendas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TiendasTableFilterComposer(
            $db: $db,
            $table: $db.tiendas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PreciosTableOrderingComposer
    extends Composer<_$BaseDatos, $PreciosTable> {
  $$PreciosTableOrderingComposer({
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

  ColumnOrderings<int> get montoCentavos => $composableBuilder(
    column: $table.montoCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cantidadMilesimas => $composableBuilder(
    column: $table.cantidadMilesimas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unidad => $composableBuilder(
    column: $table.unidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductosTableOrderingComposer get productoId {
    final $$ProductosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductosTableOrderingComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TiendasTableOrderingComposer get tiendaId {
    final $$TiendasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tiendaId,
      referencedTable: $db.tiendas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TiendasTableOrderingComposer(
            $db: $db,
            $table: $db.tiendas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PreciosTableAnnotationComposer
    extends Composer<_$BaseDatos, $PreciosTable> {
  $$PreciosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get montoCentavos => $composableBuilder(
    column: $table.montoCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cantidadMilesimas => $composableBuilder(
    column: $table.cantidadMilesimas,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Unidad, String> get unidad =>
      $composableBuilder(column: $table.unidad, builder: (column) => column);

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  $$ProductosTableAnnotationComposer get productoId {
    final $$ProductosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductosTableAnnotationComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TiendasTableAnnotationComposer get tiendaId {
    final $$TiendasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tiendaId,
      referencedTable: $db.tiendas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TiendasTableAnnotationComposer(
            $db: $db,
            $table: $db.tiendas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PreciosTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $PreciosTable,
          PrecioFila,
          $$PreciosTableFilterComposer,
          $$PreciosTableOrderingComposer,
          $$PreciosTableAnnotationComposer,
          $$PreciosTableCreateCompanionBuilder,
          $$PreciosTableUpdateCompanionBuilder,
          (PrecioFila, $$PreciosTableReferences),
          PrecioFila,
          PrefetchHooks Function({bool productoId, bool tiendaId})
        > {
  $$PreciosTableTableManager(_$BaseDatos db, $PreciosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PreciosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PreciosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PreciosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> productoId = const Value.absent(),
                Value<int> tiendaId = const Value.absent(),
                Value<int> montoCentavos = const Value.absent(),
                Value<int> cantidadMilesimas = const Value.absent(),
                Value<Unidad> unidad = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
              }) => PreciosCompanion(
                id: id,
                productoId: productoId,
                tiendaId: tiendaId,
                montoCentavos: montoCentavos,
                cantidadMilesimas: cantidadMilesimas,
                unidad: unidad,
                fecha: fecha,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int productoId,
                required int tiendaId,
                required int montoCentavos,
                required int cantidadMilesimas,
                required Unidad unidad,
                required DateTime fecha,
              }) => PreciosCompanion.insert(
                id: id,
                productoId: productoId,
                tiendaId: tiendaId,
                montoCentavos: montoCentavos,
                cantidadMilesimas: cantidadMilesimas,
                unidad: unidad,
                fecha: fecha,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PreciosTable, PrecioFila>(table),
                  $$PreciosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({productoId = false, tiendaId = false}) {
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
                    if (productoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.productoId,
                        referencedTable: $$PreciosTableReferences
                            ._productoIdTable(db),
                        referencedColumn: $$PreciosTableReferences
                            ._productoIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (tiendaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.tiendaId,
                        referencedTable: $$PreciosTableReferences
                            ._tiendaIdTable(db),
                        referencedColumn: $$PreciosTableReferences
                            ._tiendaIdTable(db)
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

typedef $$PreciosTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $PreciosTable,
      PrecioFila,
      $$PreciosTableFilterComposer,
      $$PreciosTableOrderingComposer,
      $$PreciosTableAnnotationComposer,
      $$PreciosTableCreateCompanionBuilder,
      $$PreciosTableUpdateCompanionBuilder,
      (PrecioFila, $$PreciosTableReferences),
      PrecioFila,
      PrefetchHooks Function({bool productoId, bool tiendaId})
    >;
typedef $$HistorialPreciosTableCreateCompanionBuilder =
    HistorialPreciosCompanion Function({
      Value<int> id,
      required int productoId,
      required int tiendaId,
      required int montoCentavos,
      required int cantidadMilesimas,
      required Unidad unidad,
      required DateTime fecha,
    });
typedef $$HistorialPreciosTableUpdateCompanionBuilder =
    HistorialPreciosCompanion Function({
      Value<int> id,
      Value<int> productoId,
      Value<int> tiendaId,
      Value<int> montoCentavos,
      Value<int> cantidadMilesimas,
      Value<Unidad> unidad,
      Value<DateTime> fecha,
    });

final class $$HistorialPreciosTableReferences
    extends
        BaseReferences<
          _$BaseDatos,
          $HistorialPreciosTable,
          HistorialPrecioFila
        > {
  $$HistorialPreciosTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProductosTable _productoIdTable(_$BaseDatos db) =>
      db.productos.createAlias('historial_precios__producto_id__productos__id');

  $$ProductosTableProcessedTableManager get productoId {
    final $_column = $_itemColumn<int>('producto_id')!;

    final manager = $$ProductosTableTableManager(
      $_db,
      $_db.productos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TiendasTable _tiendaIdTable(_$BaseDatos db) =>
      db.tiendas.createAlias('historial_precios__tienda_id__tiendas__id');

  $$TiendasTableProcessedTableManager get tiendaId {
    final $_column = $_itemColumn<int>('tienda_id')!;

    final manager = $$TiendasTableTableManager(
      $_db,
      $_db.tiendas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tiendaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HistorialPreciosTableFilterComposer
    extends Composer<_$BaseDatos, $HistorialPreciosTable> {
  $$HistorialPreciosTableFilterComposer({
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

  ColumnFilters<int> get montoCentavos => $composableBuilder(
    column: $table.montoCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cantidadMilesimas => $composableBuilder(
    column: $table.cantidadMilesimas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Unidad, Unidad, String> get unidad =>
      $composableBuilder(
        column: $table.unidad,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductosTableFilterComposer get productoId {
    final $$ProductosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductosTableFilterComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TiendasTableFilterComposer get tiendaId {
    final $$TiendasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tiendaId,
      referencedTable: $db.tiendas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TiendasTableFilterComposer(
            $db: $db,
            $table: $db.tiendas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HistorialPreciosTableOrderingComposer
    extends Composer<_$BaseDatos, $HistorialPreciosTable> {
  $$HistorialPreciosTableOrderingComposer({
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

  ColumnOrderings<int> get montoCentavos => $composableBuilder(
    column: $table.montoCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cantidadMilesimas => $composableBuilder(
    column: $table.cantidadMilesimas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unidad => $composableBuilder(
    column: $table.unidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductosTableOrderingComposer get productoId {
    final $$ProductosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductosTableOrderingComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TiendasTableOrderingComposer get tiendaId {
    final $$TiendasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tiendaId,
      referencedTable: $db.tiendas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TiendasTableOrderingComposer(
            $db: $db,
            $table: $db.tiendas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HistorialPreciosTableAnnotationComposer
    extends Composer<_$BaseDatos, $HistorialPreciosTable> {
  $$HistorialPreciosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get montoCentavos => $composableBuilder(
    column: $table.montoCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cantidadMilesimas => $composableBuilder(
    column: $table.cantidadMilesimas,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Unidad, String> get unidad =>
      $composableBuilder(column: $table.unidad, builder: (column) => column);

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  $$ProductosTableAnnotationComposer get productoId {
    final $$ProductosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductosTableAnnotationComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TiendasTableAnnotationComposer get tiendaId {
    final $$TiendasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tiendaId,
      referencedTable: $db.tiendas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TiendasTableAnnotationComposer(
            $db: $db,
            $table: $db.tiendas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HistorialPreciosTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $HistorialPreciosTable,
          HistorialPrecioFila,
          $$HistorialPreciosTableFilterComposer,
          $$HistorialPreciosTableOrderingComposer,
          $$HistorialPreciosTableAnnotationComposer,
          $$HistorialPreciosTableCreateCompanionBuilder,
          $$HistorialPreciosTableUpdateCompanionBuilder,
          (HistorialPrecioFila, $$HistorialPreciosTableReferences),
          HistorialPrecioFila,
          PrefetchHooks Function({bool productoId, bool tiendaId})
        > {
  $$HistorialPreciosTableTableManager(
    _$BaseDatos db,
    $HistorialPreciosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HistorialPreciosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HistorialPreciosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HistorialPreciosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> productoId = const Value.absent(),
                Value<int> tiendaId = const Value.absent(),
                Value<int> montoCentavos = const Value.absent(),
                Value<int> cantidadMilesimas = const Value.absent(),
                Value<Unidad> unidad = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
              }) => HistorialPreciosCompanion(
                id: id,
                productoId: productoId,
                tiendaId: tiendaId,
                montoCentavos: montoCentavos,
                cantidadMilesimas: cantidadMilesimas,
                unidad: unidad,
                fecha: fecha,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int productoId,
                required int tiendaId,
                required int montoCentavos,
                required int cantidadMilesimas,
                required Unidad unidad,
                required DateTime fecha,
              }) => HistorialPreciosCompanion.insert(
                id: id,
                productoId: productoId,
                tiendaId: tiendaId,
                montoCentavos: montoCentavos,
                cantidadMilesimas: cantidadMilesimas,
                unidad: unidad,
                fecha: fecha,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HistorialPreciosTable, HistorialPrecioFila>(
                    table,
                  ),
                  $$HistorialPreciosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({productoId = false, tiendaId = false}) {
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
                    if (productoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.productoId,
                        referencedTable: $$HistorialPreciosTableReferences
                            ._productoIdTable(db),
                        referencedColumn: $$HistorialPreciosTableReferences
                            ._productoIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (tiendaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.tiendaId,
                        referencedTable: $$HistorialPreciosTableReferences
                            ._tiendaIdTable(db),
                        referencedColumn: $$HistorialPreciosTableReferences
                            ._tiendaIdTable(db)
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

typedef $$HistorialPreciosTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $HistorialPreciosTable,
      HistorialPrecioFila,
      $$HistorialPreciosTableFilterComposer,
      $$HistorialPreciosTableOrderingComposer,
      $$HistorialPreciosTableAnnotationComposer,
      $$HistorialPreciosTableCreateCompanionBuilder,
      $$HistorialPreciosTableUpdateCompanionBuilder,
      (HistorialPrecioFila, $$HistorialPreciosTableReferences),
      HistorialPrecioFila,
      PrefetchHooks Function({bool productoId, bool tiendaId})
    >;
typedef $$ListasTableCreateCompanionBuilder = ListasCompanion Function({
  Value<int> id,
  required String nombre,
  Value<int?> presupuestoCentavos,
  Value<bool> archivada,
  required DateTime creadaEn,
  Value<DateTime?> archivadaEn,
});
typedef $$ListasTableUpdateCompanionBuilder = ListasCompanion Function({
  Value<int> id,
  Value<String> nombre,
  Value<int?> presupuestoCentavos,
  Value<bool> archivada,
  Value<DateTime> creadaEn,
  Value<DateTime?> archivadaEn,
});

final class $$ListasTableReferences
    extends BaseReferences<_$BaseDatos, $ListasTable, ListaFila> {
  $$ListasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ItemsListaTable, List<ItemListaFila>>
  _itemsListaRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.itemsLista,
    aliasName: 'listas__id__items_lista__lista_id',
  );

  $$ItemsListaTableProcessedTableManager get itemsListaRefs {
    final manager = $$ItemsListaTableTableManager(
      $_db,
      $_db.itemsLista,
    ).filter((f) => f.listaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_itemsListaRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ListasTableFilterComposer extends Composer<_$BaseDatos, $ListasTable> {
  $$ListasTableFilterComposer({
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

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get presupuestoCentavos => $composableBuilder(
    column: $table.presupuestoCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archivada => $composableBuilder(
    column: $table.archivada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadaEn => $composableBuilder(
    column: $table.creadaEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get archivadaEn => $composableBuilder(
    column: $table.archivadaEn,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> itemsListaRefs(
    Expression<bool> Function($$ItemsListaTableFilterComposer f) f,
  ) {
    final $$ItemsListaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itemsLista,
      getReferencedColumn: (t) => t.listaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsListaTableFilterComposer(
            $db: $db,
            $table: $db.itemsLista,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ListasTableOrderingComposer
    extends Composer<_$BaseDatos, $ListasTable> {
  $$ListasTableOrderingComposer({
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

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get presupuestoCentavos => $composableBuilder(
    column: $table.presupuestoCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archivada => $composableBuilder(
    column: $table.archivada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadaEn => $composableBuilder(
    column: $table.creadaEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get archivadaEn => $composableBuilder(
    column: $table.archivadaEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ListasTableAnnotationComposer
    extends Composer<_$BaseDatos, $ListasTable> {
  $$ListasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<int> get presupuestoCentavos => $composableBuilder(
    column: $table.presupuestoCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get archivada =>
      $composableBuilder(column: $table.archivada, builder: (column) => column);

  GeneratedColumn<DateTime> get creadaEn =>
      $composableBuilder(column: $table.creadaEn, builder: (column) => column);

  GeneratedColumn<DateTime> get archivadaEn => $composableBuilder(
    column: $table.archivadaEn,
    builder: (column) => column,
  );

  Expression<T> itemsListaRefs<T extends Object>(
    Expression<T> Function($$ItemsListaTableAnnotationComposer a) f,
  ) {
    final $$ItemsListaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itemsLista,
      getReferencedColumn: (t) => t.listaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsListaTableAnnotationComposer(
            $db: $db,
            $table: $db.itemsLista,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ListasTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $ListasTable,
          ListaFila,
          $$ListasTableFilterComposer,
          $$ListasTableOrderingComposer,
          $$ListasTableAnnotationComposer,
          $$ListasTableCreateCompanionBuilder,
          $$ListasTableUpdateCompanionBuilder,
          (ListaFila, $$ListasTableReferences),
          ListaFila,
          PrefetchHooks Function({bool itemsListaRefs})
        > {
  $$ListasTableTableManager(_$BaseDatos db, $ListasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ListasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ListasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ListasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<int?> presupuestoCentavos = const Value.absent(),
                Value<bool> archivada = const Value.absent(),
                Value<DateTime> creadaEn = const Value.absent(),
                Value<DateTime?> archivadaEn = const Value.absent(),
              }) => ListasCompanion(
                id: id,
                nombre: nombre,
                presupuestoCentavos: presupuestoCentavos,
                archivada: archivada,
                creadaEn: creadaEn,
                archivadaEn: archivadaEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nombre,
                Value<int?> presupuestoCentavos = const Value.absent(),
                Value<bool> archivada = const Value.absent(),
                required DateTime creadaEn,
                Value<DateTime?> archivadaEn = const Value.absent(),
              }) => ListasCompanion.insert(
                id: id,
                nombre: nombre,
                presupuestoCentavos: presupuestoCentavos,
                archivada: archivada,
                creadaEn: creadaEn,
                archivadaEn: archivadaEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ListasTable, ListaFila>(table),
                  $$ListasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({itemsListaRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (itemsListaRefs) db.itemsLista],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (itemsListaRefs)
                    await $_getPrefetchedDataByColumns<
                      ListaFila,
                      $ListasTable,
                      ItemListaFila,
                      $ItemsListaTable
                    >(
                      currentTable: table,
                      referencedTable: $$ListasTableReferences
                          ._itemsListaRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ListasTableReferences(db, table, p0).itemsListaRefs,
                      currentColumn: 'id',
                      referencedColumn: 'lista_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ListasTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $ListasTable,
      ListaFila,
      $$ListasTableFilterComposer,
      $$ListasTableOrderingComposer,
      $$ListasTableAnnotationComposer,
      $$ListasTableCreateCompanionBuilder,
      $$ListasTableUpdateCompanionBuilder,
      (ListaFila, $$ListasTableReferences),
      ListaFila,
      PrefetchHooks Function({bool itemsListaRefs})
    >;
typedef $$ItemsListaTableCreateCompanionBuilder = ItemsListaCompanion Function({
  Value<int> id,
  required int listaId,
  Value<int?> productoId,
  required String nombreProducto,
  required int cantidadMilesimas,
  required Unidad unidad,
  required Categoria categoria,
  required int orden,
  Value<bool> marcado,
  required DateTime agregadoEn,
  Value<int?> costoGuardadoCentavos,
  Value<String?> tiendaGuardada,
});
typedef $$ItemsListaTableUpdateCompanionBuilder = ItemsListaCompanion Function({
  Value<int> id,
  Value<int> listaId,
  Value<int?> productoId,
  Value<String> nombreProducto,
  Value<int> cantidadMilesimas,
  Value<Unidad> unidad,
  Value<Categoria> categoria,
  Value<int> orden,
  Value<bool> marcado,
  Value<DateTime> agregadoEn,
  Value<int?> costoGuardadoCentavos,
  Value<String?> tiendaGuardada,
});

final class $$ItemsListaTableReferences
    extends BaseReferences<_$BaseDatos, $ItemsListaTable, ItemListaFila> {
  $$ItemsListaTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ListasTable _listaIdTable(_$BaseDatos db) =>
      db.listas.createAlias('items_lista__lista_id__listas__id');

  $$ListasTableProcessedTableManager get listaId {
    final $_column = $_itemColumn<int>('lista_id')!;

    final manager = $$ListasTableTableManager(
      $_db,
      $_db.listas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_listaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProductosTable _productoIdTable(_$BaseDatos db) =>
      db.productos.createAlias('items_lista__producto_id__productos__id');

  $$ProductosTableProcessedTableManager? get productoId {
    final $_column = $_itemColumn<int>('producto_id');
    if ($_column == null) return null;
    final manager = $$ProductosTableTableManager(
      $_db,
      $_db.productos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ItemsListaTableFilterComposer
    extends Composer<_$BaseDatos, $ItemsListaTable> {
  $$ItemsListaTableFilterComposer({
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

  ColumnFilters<String> get nombreProducto => $composableBuilder(
    column: $table.nombreProducto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cantidadMilesimas => $composableBuilder(
    column: $table.cantidadMilesimas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Unidad, Unidad, String> get unidad =>
      $composableBuilder(
        column: $table.unidad,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Categoria, Categoria, String> get categoria =>
      $composableBuilder(
        column: $table.categoria,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get marcado => $composableBuilder(
    column: $table.marcado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get agregadoEn => $composableBuilder(
    column: $table.agregadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costoGuardadoCentavos => $composableBuilder(
    column: $table.costoGuardadoCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tiendaGuardada => $composableBuilder(
    column: $table.tiendaGuardada,
    builder: (column) => ColumnFilters(column),
  );

  $$ListasTableFilterComposer get listaId {
    final $$ListasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listaId,
      referencedTable: $db.listas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListasTableFilterComposer(
            $db: $db,
            $table: $db.listas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductosTableFilterComposer get productoId {
    final $$ProductosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductosTableFilterComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItemsListaTableOrderingComposer
    extends Composer<_$BaseDatos, $ItemsListaTable> {
  $$ItemsListaTableOrderingComposer({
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

  ColumnOrderings<String> get nombreProducto => $composableBuilder(
    column: $table.nombreProducto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cantidadMilesimas => $composableBuilder(
    column: $table.cantidadMilesimas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unidad => $composableBuilder(
    column: $table.unidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoria => $composableBuilder(
    column: $table.categoria,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get marcado => $composableBuilder(
    column: $table.marcado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get agregadoEn => $composableBuilder(
    column: $table.agregadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costoGuardadoCentavos => $composableBuilder(
    column: $table.costoGuardadoCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tiendaGuardada => $composableBuilder(
    column: $table.tiendaGuardada,
    builder: (column) => ColumnOrderings(column),
  );

  $$ListasTableOrderingComposer get listaId {
    final $$ListasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listaId,
      referencedTable: $db.listas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListasTableOrderingComposer(
            $db: $db,
            $table: $db.listas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductosTableOrderingComposer get productoId {
    final $$ProductosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductosTableOrderingComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItemsListaTableAnnotationComposer
    extends Composer<_$BaseDatos, $ItemsListaTable> {
  $$ItemsListaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombreProducto => $composableBuilder(
    column: $table.nombreProducto,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cantidadMilesimas => $composableBuilder(
    column: $table.cantidadMilesimas,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Unidad, String> get unidad =>
      $composableBuilder(column: $table.unidad, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Categoria, String> get categoria =>
      $composableBuilder(column: $table.categoria, builder: (column) => column);

  GeneratedColumn<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => column);

  GeneratedColumn<bool> get marcado =>
      $composableBuilder(column: $table.marcado, builder: (column) => column);

  GeneratedColumn<DateTime> get agregadoEn => $composableBuilder(
    column: $table.agregadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<int> get costoGuardadoCentavos => $composableBuilder(
    column: $table.costoGuardadoCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tiendaGuardada => $composableBuilder(
    column: $table.tiendaGuardada,
    builder: (column) => column,
  );

  $$ListasTableAnnotationComposer get listaId {
    final $$ListasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listaId,
      referencedTable: $db.listas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListasTableAnnotationComposer(
            $db: $db,
            $table: $db.listas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductosTableAnnotationComposer get productoId {
    final $$ProductosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductosTableAnnotationComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItemsListaTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $ItemsListaTable,
          ItemListaFila,
          $$ItemsListaTableFilterComposer,
          $$ItemsListaTableOrderingComposer,
          $$ItemsListaTableAnnotationComposer,
          $$ItemsListaTableCreateCompanionBuilder,
          $$ItemsListaTableUpdateCompanionBuilder,
          (ItemListaFila, $$ItemsListaTableReferences),
          ItemListaFila,
          PrefetchHooks Function({bool listaId, bool productoId})
        > {
  $$ItemsListaTableTableManager(_$BaseDatos db, $ItemsListaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemsListaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemsListaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemsListaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> listaId = const Value.absent(),
                Value<int?> productoId = const Value.absent(),
                Value<String> nombreProducto = const Value.absent(),
                Value<int> cantidadMilesimas = const Value.absent(),
                Value<Unidad> unidad = const Value.absent(),
                Value<Categoria> categoria = const Value.absent(),
                Value<int> orden = const Value.absent(),
                Value<bool> marcado = const Value.absent(),
                Value<DateTime> agregadoEn = const Value.absent(),
                Value<int?> costoGuardadoCentavos = const Value.absent(),
                Value<String?> tiendaGuardada = const Value.absent(),
              }) => ItemsListaCompanion(
                id: id,
                listaId: listaId,
                productoId: productoId,
                nombreProducto: nombreProducto,
                cantidadMilesimas: cantidadMilesimas,
                unidad: unidad,
                categoria: categoria,
                orden: orden,
                marcado: marcado,
                agregadoEn: agregadoEn,
                costoGuardadoCentavos: costoGuardadoCentavos,
                tiendaGuardada: tiendaGuardada,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int listaId,
                Value<int?> productoId = const Value.absent(),
                required String nombreProducto,
                required int cantidadMilesimas,
                required Unidad unidad,
                required Categoria categoria,
                required int orden,
                Value<bool> marcado = const Value.absent(),
                required DateTime agregadoEn,
                Value<int?> costoGuardadoCentavos = const Value.absent(),
                Value<String?> tiendaGuardada = const Value.absent(),
              }) => ItemsListaCompanion.insert(
                id: id,
                listaId: listaId,
                productoId: productoId,
                nombreProducto: nombreProducto,
                cantidadMilesimas: cantidadMilesimas,
                unidad: unidad,
                categoria: categoria,
                orden: orden,
                marcado: marcado,
                agregadoEn: agregadoEn,
                costoGuardadoCentavos: costoGuardadoCentavos,
                tiendaGuardada: tiendaGuardada,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItemsListaTable, ItemListaFila>(table),
                  $$ItemsListaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({listaId = false, productoId = false}) {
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
                    if (listaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.listaId,
                        referencedTable: $$ItemsListaTableReferences
                            ._listaIdTable(db),
                        referencedColumn: $$ItemsListaTableReferences
                            ._listaIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (productoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.productoId,
                        referencedTable: $$ItemsListaTableReferences
                            ._productoIdTable(db),
                        referencedColumn: $$ItemsListaTableReferences
                            ._productoIdTable(db)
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

typedef $$ItemsListaTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $ItemsListaTable,
      ItemListaFila,
      $$ItemsListaTableFilterComposer,
      $$ItemsListaTableOrderingComposer,
      $$ItemsListaTableAnnotationComposer,
      $$ItemsListaTableCreateCompanionBuilder,
      $$ItemsListaTableUpdateCompanionBuilder,
      (ItemListaFila, $$ItemsListaTableReferences),
      ItemListaFila,
      PrefetchHooks Function({bool listaId, bool productoId})
    >;
typedef $$ResumenesCompraTableCreateCompanionBuilder =
    ResumenesCompraCompanion Function({
      Value<int> id,
      required String nombreLista,
      required int gastadoCentavos,
      Value<int?> presupuestoCentavos,
      required DateTime fecha,
    });
typedef $$ResumenesCompraTableUpdateCompanionBuilder =
    ResumenesCompraCompanion Function({
      Value<int> id,
      Value<String> nombreLista,
      Value<int> gastadoCentavos,
      Value<int?> presupuestoCentavos,
      Value<DateTime> fecha,
    });

class $$ResumenesCompraTableFilterComposer
    extends Composer<_$BaseDatos, $ResumenesCompraTable> {
  $$ResumenesCompraTableFilterComposer({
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

  ColumnFilters<String> get nombreLista => $composableBuilder(
    column: $table.nombreLista,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gastadoCentavos => $composableBuilder(
    column: $table.gastadoCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get presupuestoCentavos => $composableBuilder(
    column: $table.presupuestoCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ResumenesCompraTableOrderingComposer
    extends Composer<_$BaseDatos, $ResumenesCompraTable> {
  $$ResumenesCompraTableOrderingComposer({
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

  ColumnOrderings<String> get nombreLista => $composableBuilder(
    column: $table.nombreLista,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gastadoCentavos => $composableBuilder(
    column: $table.gastadoCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get presupuestoCentavos => $composableBuilder(
    column: $table.presupuestoCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ResumenesCompraTableAnnotationComposer
    extends Composer<_$BaseDatos, $ResumenesCompraTable> {
  $$ResumenesCompraTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombreLista => $composableBuilder(
    column: $table.nombreLista,
    builder: (column) => column,
  );

  GeneratedColumn<int> get gastadoCentavos => $composableBuilder(
    column: $table.gastadoCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get presupuestoCentavos => $composableBuilder(
    column: $table.presupuestoCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);
}

class $$ResumenesCompraTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $ResumenesCompraTable,
          ResumenCompraFila,
          $$ResumenesCompraTableFilterComposer,
          $$ResumenesCompraTableOrderingComposer,
          $$ResumenesCompraTableAnnotationComposer,
          $$ResumenesCompraTableCreateCompanionBuilder,
          $$ResumenesCompraTableUpdateCompanionBuilder,
          (
            ResumenCompraFila,
            BaseReferences<
              _$BaseDatos,
              $ResumenesCompraTable,
              ResumenCompraFila
            >,
          ),
          ResumenCompraFila,
          PrefetchHooks Function()
        > {
  $$ResumenesCompraTableTableManager(
    _$BaseDatos db,
    $ResumenesCompraTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ResumenesCompraTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ResumenesCompraTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ResumenesCompraTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nombreLista = const Value.absent(),
                Value<int> gastadoCentavos = const Value.absent(),
                Value<int?> presupuestoCentavos = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
              }) => ResumenesCompraCompanion(
                id: id,
                nombreLista: nombreLista,
                gastadoCentavos: gastadoCentavos,
                presupuestoCentavos: presupuestoCentavos,
                fecha: fecha,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nombreLista,
                required int gastadoCentavos,
                Value<int?> presupuestoCentavos = const Value.absent(),
                required DateTime fecha,
              }) => ResumenesCompraCompanion.insert(
                id: id,
                nombreLista: nombreLista,
                gastadoCentavos: gastadoCentavos,
                presupuestoCentavos: presupuestoCentavos,
                fecha: fecha,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ResumenesCompraTable, ResumenCompraFila>(table),
                  BaseReferences<
                    _$BaseDatos,
                    $ResumenesCompraTable,
                    ResumenCompraFila
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ResumenesCompraTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $ResumenesCompraTable,
      ResumenCompraFila,
      $$ResumenesCompraTableFilterComposer,
      $$ResumenesCompraTableOrderingComposer,
      $$ResumenesCompraTableAnnotationComposer,
      $$ResumenesCompraTableCreateCompanionBuilder,
      $$ResumenesCompraTableUpdateCompanionBuilder,
      (
        ResumenCompraFila,
        BaseReferences<_$BaseDatos, $ResumenesCompraTable, ResumenCompraFila>,
      ),
      ResumenCompraFila,
      PrefetchHooks Function()
    >;

class $BaseDatosManager {
  final _$BaseDatos _db;
  $BaseDatosManager(this._db);
  $$AjustesTableTableManager get ajustes =>
      $$AjustesTableTableManager(_db, _db.ajustes);
  $$TiendasTableTableManager get tiendas =>
      $$TiendasTableTableManager(_db, _db.tiendas);
  $$ProductosTableTableManager get productos =>
      $$ProductosTableTableManager(_db, _db.productos);
  $$PreciosTableTableManager get precios =>
      $$PreciosTableTableManager(_db, _db.precios);
  $$HistorialPreciosTableTableManager get historialPrecios =>
      $$HistorialPreciosTableTableManager(_db, _db.historialPrecios);
  $$ListasTableTableManager get listas =>
      $$ListasTableTableManager(_db, _db.listas);
  $$ItemsListaTableTableManager get itemsLista =>
      $$ItemsListaTableTableManager(_db, _db.itemsLista);
  $$ResumenesCompraTableTableManager get resumenesCompra =>
      $$ResumenesCompraTableTableManager(_db, _db.resumenesCompra);
}

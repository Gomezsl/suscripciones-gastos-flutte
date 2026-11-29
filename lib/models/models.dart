import 'package:uuid/uuid.dart';

const _uuid = Uuid();

String nuevoId() => _uuid.v4();

/// Categorías disponibles para suscripciones y gastos.
const List<String> categoriasSuscripcion = [
  'Streaming',
  'Música',
  'Internet',
  'Gimnasio',
  'Software',
  'Juegos',
  'Nube',
  'Otros',
];

const List<String> categoriasGasto = [
  'Renta',
  'Comida',
  'Super',
  'Transporte',
  'Servicios',
  'Ocio',
  'Otros',
];

const List<String> ciclos = ['semanal', 'mensual', 'trimestral', 'anual'];

/// Convierte un ciclo a su costo mensual equivalente.
double costoMensual(String ciclo, double costo) {
  switch (ciclo) {
    case 'semanal':
      return costo * 52 / 12;
    case 'trimestral':
      return costo / 3;
    case 'anual':
      return costo / 12;
    case 'mensual':
    default:
      return costo;
  }
}

/// Avanza una fecha según el ciclo de cobro.
DateTime avanzarFecha(DateTime fecha, String ciclo) {
  switch (ciclo) {
    case 'semanal':
      return fecha.add(const Duration(days: 7));
    case 'trimestral':
      return DateTime(fecha.year, fecha.month + 3, fecha.day);
    case 'anual':
      return DateTime(fecha.year + 1, fecha.month, fecha.day);
    case 'mensual':
    default:
      return DateTime(fecha.year, fecha.month + 1, fecha.day);
  }
}

class Person {
  final String id;
  final String nombre;
  final int color;

  const Person({required this.id, required this.nombre, required this.color});

  factory Person.nueva(String nombre, int color) =>
      Person(id: nuevoId(), nombre: nombre, color: color);

  Person copyWith({String? id, String? nombre, int? color}) => Person(
        id: id ?? this.id,
        nombre: nombre ?? this.nombre,
        color: color ?? this.color,
      );

  Map<String, dynamic> toJson() =>
      {'id': id, 'nombre': nombre, 'color': color};

  factory Person.fromJson(Map<String, dynamic> json) => Person(
        id: json['id'] as String,
        nombre: json['nombre'] as String,
        color: json['color'] as int,
      );
}

class Subscription {
  final String id;
  final String nombre;
  final double costo;
  final String moneda;
  final String ciclo;
  final int diaCobro;
  final DateTime proximoPago;
  final String categoria;
  final int color;
  final bool activa;
  final bool compartida;
  final List<String> personas;

  const Subscription({
    required this.id,
    required this.nombre,
    required this.costo,
    this.moneda = 'MXN',
    this.ciclo = 'mensual',
    required this.diaCobro,
    required this.proximoPago,
    required this.categoria,
    required this.color,
    this.activa = true,
    this.compartida = false,
    this.personas = const [],
  });

  double get costoMensualEquivalente => costoMensual(ciclo, costo);

  Subscription copyWith({
    String? id,
    String? nombre,
    double? costo,
    String? moneda,
    String? ciclo,
    int? diaCobro,
    DateTime? proximoPago,
    String? categoria,
    int? color,
    bool? activa,
    bool? compartida,
    List<String>? personas,
  }) =>
      Subscription(
        id: id ?? this.id,
        nombre: nombre ?? this.nombre,
        costo: costo ?? this.costo,
        moneda: moneda ?? this.moneda,
        ciclo: ciclo ?? this.ciclo,
        diaCobro: diaCobro ?? this.diaCobro,
        proximoPago: proximoPago ?? this.proximoPago,
        categoria: categoria ?? this.categoria,
        color: color ?? this.color,
        activa: activa ?? this.activa,
        compartida: compartida ?? this.compartida,
        personas: personas ?? this.personas,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'nombre': nombre,
        'costo': costo,
        'moneda': moneda,
        'ciclo': ciclo,
        'diaCobro': diaCobro,
        'proximoPago': proximoPago.toIso8601String(),
        'categoria': categoria,
        'color': color,
        'activa': activa,
        'compartida': compartida,
        'personas': personas,
      };

  factory Subscription.fromJson(Map<String, dynamic> json) => Subscription(
        id: json['id'] as String,
        nombre: json['nombre'] as String,
        costo: (json['costo'] as num).toDouble(),
        moneda: json['moneda'] as String? ?? 'MXN',
        ciclo: json['ciclo'] as String? ?? 'mensual',
        diaCobro: json['diaCobro'] as int,
        proximoPago: DateTime.parse(json['proximoPago'] as String),
        categoria: json['categoria'] as String,
        color: json['color'] as int,
        activa: json['activa'] as bool? ?? true,
        compartida: json['compartida'] as bool? ?? false,
        personas: (json['personas'] as List<dynamic>? ?? [])
            .map((e) => e as String)
            .toList(),
      );
}

class InstallmentPurchase {
  final String id;
  final String nombre;
  final double total;
  final double pagado;
  final int cuotasTotales;
  final int cuotasPagadas;
  final double montoCuota;
  final DateTime fechaInicio;
  final String tienda;

  const InstallmentPurchase({
    required this.id,
    required this.nombre,
    required this.total,
    this.pagado = 0,
    required this.cuotasTotales,
    this.cuotasPagadas = 0,
    required this.montoCuota,
    required this.fechaInicio,
    this.tienda = '',
  });

  double get restante => (total - pagado).clamp(0, total);
  double get progreso =>
      cuotasTotales == 0 ? 0 : cuotasPagadas / cuotasTotales;
  bool get terminada => cuotasPagadas >= cuotasTotales;
  int get cuotasRestantes => (cuotasTotales - cuotasPagadas).clamp(0, cuotasTotales);

  InstallmentPurchase copyWith({
    String? id,
    String? nombre,
    double? total,
    double? pagado,
    int? cuotasTotales,
    int? cuotasPagadas,
    double? montoCuota,
    DateTime? fechaInicio,
    String? tienda,
  }) =>
      InstallmentPurchase(
        id: id ?? this.id,
        nombre: nombre ?? this.nombre,
        total: total ?? this.total,
        pagado: pagado ?? this.pagado,
        cuotasTotales: cuotasTotales ?? this.cuotasTotales,
        cuotasPagadas: cuotasPagadas ?? this.cuotasPagadas,
        montoCuota: montoCuota ?? this.montoCuota,
        fechaInicio: fechaInicio ?? this.fechaInicio,
        tienda: tienda ?? this.tienda,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'nombre': nombre,
        'total': total,
        'pagado': pagado,
        'cuotasTotales': cuotasTotales,
        'cuotasPagadas': cuotasPagadas,
        'montoCuota': montoCuota,
        'fechaInicio': fechaInicio.toIso8601String(),
        'tienda': tienda,
      };

  factory InstallmentPurchase.fromJson(Map<String, dynamic> json) =>
      InstallmentPurchase(
        id: json['id'] as String,
        nombre: json['nombre'] as String,
        total: (json['total'] as num).toDouble(),
        pagado: (json['pagado'] as num?)?.toDouble() ?? 0,
        cuotasTotales: json['cuotasTotales'] as int,
        cuotasPagadas: json['cuotasPagadas'] as int? ?? 0,
        montoCuota: (json['montoCuota'] as num).toDouble(),
        fechaInicio: DateTime.parse(json['fechaInicio'] as String),
        tienda: json['tienda'] as String? ?? '',
      );
}

class SharedExpense {
  final String id;
  final String titulo;
  final double montoTotal;
  final String pagadoPor;
  final List<String> participantes;
  final Map<String, double> reparto;
  final DateTime fecha;
  final String categoria;
  final bool saldado;

  const SharedExpense({
    required this.id,
    required this.titulo,
    required this.montoTotal,
    required this.pagadoPor,
    required this.participantes,
    required this.reparto,
    required this.fecha,
    required this.categoria,
    this.saldado = false,
  });

  /// Reparto equitativo entre los participantes.
  static Map<String, double> repartoEquitativo(
      List<String> participantes, double montoTotal) {
    if (participantes.isEmpty) return {};
    final parte = montoTotal / participantes.length;
    return {for (final p in participantes) p: parte};
  }

  /// Lo que cada participante debe del gasto (sin contar a quien pagó).
  /// Si el gasto está saldado, nadie debe nada.
  Map<String, double> deudas() {
    if (saldado) return {};
    final resultado = <String, double>{};
    for (final p in participantes) {
      if (p == pagadoPor) continue;
      resultado[p] = reparto[p] ?? 0;
    }
    return resultado;
  }

  SharedExpense copyWith({
    String? id,
    String? titulo,
    double? montoTotal,
    String? pagadoPor,
    List<String>? participantes,
    Map<String, double>? reparto,
    DateTime? fecha,
    String? categoria,
    bool? saldado,
  }) =>
      SharedExpense(
        id: id ?? this.id,
        titulo: titulo ?? this.titulo,
        montoTotal: montoTotal ?? this.montoTotal,
        pagadoPor: pagadoPor ?? this.pagadoPor,
        participantes: participantes ?? this.participantes,
        reparto: reparto ?? this.reparto,
        fecha: fecha ?? this.fecha,
        categoria: categoria ?? this.categoria,
        saldado: saldado ?? this.saldado,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'titulo': titulo,
        'montoTotal': montoTotal,
        'pagadoPor': pagadoPor,
        'participantes': participantes,
        'reparto': reparto,
        'fecha': fecha.toIso8601String(),
        'categoria': categoria,
        'saldado': saldado,
      };

  factory SharedExpense.fromJson(Map<String, dynamic> json) =>
      SharedExpense(
        id: json['id'] as String,
        titulo: json['titulo'] as String,
        montoTotal: (json['montoTotal'] as num).toDouble(),
        pagadoPor: json['pagadoPor'] as String,
        participantes: (json['participantes'] as List<dynamic>)
            .map((e) => e as String)
            .toList(),
        reparto: (json['reparto'] as Map<String, dynamic>).map(
          (k, v) => MapEntry(k, (v as num).toDouble()),
        ),
        fecha: DateTime.parse(json['fecha'] as String),
        categoria: json['categoria'] as String,
        saldado: json['saldado'] as bool? ?? false,
      );
}

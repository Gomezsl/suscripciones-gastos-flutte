import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

class AppProvider extends ChangeNotifier {
  static const _kSubs = 'suscripciones';
  static const _kPlazos = 'plazos';
  static const _kGastos = 'gastos';
  static const _kPersonas = 'personas';
  static const _kSeed = 'datos_ejemplo_cargados';

  List<Subscription> suscripciones = [];
  List<InstallmentPurchase> plazos = [];
  List<SharedExpense> gastosCompartidos = [];
  List<Person> personas = [];

  bool cargado = false;

  Future<void> cargar() async {
    final prefs = await SharedPreferences.getInstance();
    final yaSembrado = prefs.getBool(_kSeed) ?? false;

    if (!yaSembrado) {
      _cargarDatosEjemplo();
      await guardar();
      await prefs.setBool(_kSeed, true);
    } else {
      suscripciones = _decodificarLista(
        prefs.getString(_kSubs),
        Subscription.fromJson,
      );
      plazos = _decodificarLista(
        prefs.getString(_kPlazos),
        InstallmentPurchase.fromJson,
      );
      gastosCompartidos = _decodificarLista(
        prefs.getString(_kGastos),
        SharedExpense.fromJson,
      );
      personas = _decodificarLista(
        prefs.getString(_kPersonas),
        Person.fromJson,
      );
    }
    cargado = true;
    notifyListeners();
  }

  List<T> _decodificarLista<T>(
    String? jsonStr,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (jsonStr == null || jsonStr.isEmpty) return <T>[];
    final lista = jsonDecode(jsonStr) as List<dynamic>;
    return lista
        .map((e) => fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> guardar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kSubs,
      jsonEncode(suscripciones.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      _kPlazos,
      jsonEncode(plazos.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      _kGastos,
      jsonEncode(gastosCompartidos.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      _kPersonas,
      jsonEncode(personas.map((e) => e.toJson()).toList()),
    );
  }

  void _cargarDatosEjemplo() {
    final ahora = DateTime.now();
    final yo = Person(id: 'yo', nombre: 'Yo', color: 0xFF2ECC71);
    final ana = Person(id: 'ana', nombre: 'Ana', color: 0xFF3498DB);
    final luis = Person(id: 'luis', nombre: 'Luis', color: 0xFFE67E22);
    final maria = Person(id: 'maria', nombre: 'María', color: 0xFF9B59B6);
    personas = [yo, ana, luis, maria];

    DateTime proximo(int dia) {
      final esteMes = DateTime(ahora.year, ahora.month, dia);
      return esteMes.isBefore(ahora)
          ? DateTime(ahora.year, ahora.month + 1, dia)
          : esteMes;
    }

    suscripciones = [
      Subscription(
        id: nuevoId(),
        nombre: 'Netflix',
        costo: 219,
        ciclo: 'mensual',
        diaCobro: 5,
        proximoPago: proximo(5),
        categoria: 'Streaming',
        color: 0xFFE50914,
      ),
      Subscription(
        id: nuevoId(),
        nombre: 'Spotify',
        costo: 129,
        ciclo: 'mensual',
        diaCobro: 12,
        proximoPago: proximo(12),
        categoria: 'Música',
        color: 0xFF1DB954,
      ),
      Subscription(
        id: nuevoId(),
        nombre: 'YouTube Premium',
        costo: 159,
        ciclo: 'mensual',
        diaCobro: 20,
        proximoPago: proximo(20),
        categoria: 'Streaming',
        color: 0xFFFF0000,
      ),
      Subscription(
        id: nuevoId(),
        nombre: 'Gym',
        costo: 499,
        ciclo: 'mensual',
        diaCobro: 1,
        proximoPago: proximo(1),
        categoria: 'Gimnasio',
        color: 0xFFF39C12,
      ),
      Subscription(
        id: nuevoId(),
        nombre: 'Internet',
        costo: 599,
        ciclo: 'mensual',
        diaCobro: 15,
        proximoPago: proximo(15),
        categoria: 'Internet',
        color: 0xFF3498DB,
        compartida: true,
        personas: ['Yo', 'Ana'],
      ),
    ];

    plazos = [
      InstallmentPurchase(
        id: nuevoId(),
        nombre: 'Celular',
        total: 12000,
        pagado: 3000,
        cuotasTotales: 12,
        cuotasPagadas: 3,
        montoCuota: 1000,
        fechaInicio: DateTime(ahora.year, ahora.month - 3, 10),
        tienda: 'Liverpool',
      ),
      InstallmentPurchase(
        id: nuevoId(),
        nombre: 'Laptop',
        total: 18000,
        pagado: 6000,
        cuotasTotales: 6,
        cuotasPagadas: 2,
        montoCuota: 3000,
        fechaInicio: DateTime(ahora.year, ahora.month - 2, 5),
        tienda: 'Amazon',
      ),
    ];

    gastosCompartidos = [
      SharedExpense(
        id: nuevoId(),
        titulo: 'Renta',
        montoTotal: 9000,
        pagadoPor: 'Yo',
        participantes: ['Yo', 'Ana', 'Luis'],
        reparto: SharedExpense.repartoEquitativo(
          ['Yo', 'Ana', 'Luis'],
          9000,
        ),
        fecha: DateTime(ahora.year, ahora.month, 1),
        categoria: 'Renta',
      ),
      SharedExpense(
        id: nuevoId(),
        titulo: 'Super',
        montoTotal: 1500,
        pagadoPor: 'Ana',
        participantes: ['Yo', 'Ana'],
        reparto: SharedExpense.repartoEquitativo(['Yo', 'Ana'], 1500),
        fecha: ahora.subtract(const Duration(days: 3)),
        categoria: 'Super',
      ),
      SharedExpense(
        id: nuevoId(),
        titulo: 'Cena con amigos',
        montoTotal: 1200,
        pagadoPor: 'Luis',
        participantes: ['Yo', 'Ana', 'Luis', 'María'],
        reparto: SharedExpense.repartoEquitativo(
          ['Yo', 'Ana', 'Luis', 'María'],
          1200,
        ),
        fecha: ahora.subtract(const Duration(days: 1)),
        categoria: 'Comida',
      ),
    ];
  }

  // ---------- Suscripciones ----------

  Future<void> agregarSuscripcion(Subscription s) async {
    suscripciones.add(s);
    await guardar();
    notifyListeners();
  }

  Future<void> editarSuscripcion(Subscription s) async {
    final i = suscripciones.indexWhere((e) => e.id == s.id);
    if (i == -1) return;
    suscripciones[i] = s;
    await guardar();
    notifyListeners();
  }

  Future<void> eliminarSuscripcion(String id) async {
    suscripciones.removeWhere((e) => e.id == id);
    await guardar();
    notifyListeners();
  }

  Future<void> cambiarActiva(Subscription s, bool activa) async {
    await editarSuscripcion(s.copyWith(activa: activa));
  }

  /// Marca la suscripción como pagada y avanza el próximo pago según su ciclo.
  Future<void> marcarPagada(Subscription s) async {
    final avanzada = s.copyWith(
      proximoPago: avanzarFecha(s.proximoPago, s.ciclo),
      diaCobro: avanzarFecha(s.proximoPago, s.ciclo).day,
    );
    await editarSuscripcion(avanzada);
  }

  // ---------- Compras a plazos ----------

  Future<void> agregarPlazo(InstallmentPurchase p) async {
    plazos.add(p);
    await guardar();
    notifyListeners();
  }

  Future<void> eliminarPlazo(String id) async {
    plazos.removeWhere((e) => e.id == id);
    await guardar();
    notifyListeners();
  }

  /// Paga una cuota: suma el monto y avanza el contador, sin pasarse del total.
  Future<void> pagarCuota(InstallmentPurchase p) async {
    if (p.terminada) return;
    final i = plazos.indexWhere((e) => e.id == p.id);
    if (i == -1) return;
    final pagado = (p.pagado + p.montoCuota).clamp(0.0, p.total);
    plazos[i] = p.copyWith(
      pagado: pagado,
      cuotasPagadas: p.cuotasPagadas + 1,
    );
    await guardar();
    notifyListeners();
  }

  // ---------- Gastos compartidos ----------

  Future<void> agregarGastoCompartido(SharedExpense g) async {
    gastosCompartidos.add(g);
    await guardar();
    notifyListeners();
  }

  Future<void> eliminarGastoCompartido(String id) async {
    gastosCompartidos.removeWhere((e) => e.id == id);
    await guardar();
    notifyListeners();
  }

  /// Marca un gasto como saldado: deja de contar en los balances.
  Future<void> saldarGasto(SharedExpense g) async {
    final i = gastosCompartidos.indexWhere((e) => e.id == g.id);
    if (i == -1) return;
    gastosCompartidos[i] = g.copyWith(saldado: true);
    await guardar();
    notifyListeners();
  }

  /// Salda una deuda con una persona: marca como saldados todos los gastos
  /// no saldados en los que esa persona le debe a alguien (o le deben a ella).
  Future<void> saldarDeudaCon(String nombrePersona) async {
    var cambio = false;
    for (var i = 0; i < gastosCompartidos.length; i++) {
      final g = gastosCompartidos[i];
      if (g.saldado) continue;
      final deudas = g.deudas();
      final leDeben = g.pagadoPor == nombrePersona && deudas.isNotEmpty;
      final debe = deudas.containsKey(nombrePersona);
      if (leDeben || debe) {
        gastosCompartidos[i] = g.copyWith(saldado: true);
        cambio = true;
      }
    }
    if (cambio) {
      await guardar();
      notifyListeners();
    }
  }

  // ---------- Getters / cálculos ----------

  double get totalMensualSuscripciones => suscripciones
      .where((s) => s.activa)
      .fold(0, (suma, s) => suma + s.costoMensualEquivalente);

  List<Subscription> get proximosPagos {
    final lista = suscripciones.where((s) => s.activa).toList()
      ..sort((a, b) => a.proximoPago.compareTo(b.proximoPago));
    return lista;
  }

  double get totalProximos7Dias {
    final limite = DateTime.now().add(const Duration(days: 7));
    return suscripciones
        .where((s) => s.activa && !s.proximoPago.isAfter(limite))
        .fold(0, (suma, s) => suma + s.costo);
  }

  double get totalRestantePlazos =>
      plazos.fold(0, (suma, p) => suma + p.restante);

  double get totalPagadoPlazos =>
      plazos.fold(0, (suma, p) => suma + p.pagado);

  /// Balance por persona: positivo = le deben, negativo = debe.
  /// "Yo" es la referencia: lo que otros me deben menos lo que yo debo.
  Map<String, double> get balancesPorPersona {
    final balances = <String, double>{};
    for (final persona in personas) {
      balances[persona.nombre] = 0;
    }
    for (final g in gastosCompartidos) {
      if (g.saldado) continue;
      for (final entry in g.deudas().entries) {
        // Quien debe, baja su balance; a quien pagó, le sube.
        balances[entry.key] = (balances[entry.key] ?? 0) - entry.value;
        balances[g.pagadoPor] =
            (balances[g.pagadoPor] ?? 0) + entry.value;
      }
    }
    return balances;
  }

  /// Lo que a mí ("Yo") me deben los demás.
  double get totalMeDeben {
    final mio = balancesPorPersona['Yo'] ?? 0;
    return mio > 0 ? mio : 0;
  }

  /// Lo que yo ("Yo") debo a los demás.
  double get totalDebo {
    final mio = balancesPorPersona['Yo'] ?? 0;
    return mio < 0 ? -mio : 0;
  }
}

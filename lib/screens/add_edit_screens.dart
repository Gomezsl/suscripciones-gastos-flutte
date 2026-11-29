import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/app_provider.dart';
import '../widgets/widgets.dart';

const List<int> coloresDisponibles = [
  0xFFE50914,
  0xFF1DB954,
  0xFF3498DB,
  0xFF2ECC71,
  0xFFF39C12,
  0xFF9B59B6,
  0xFFE67E22,
  0xFF1ABC9C,
];

double? _parsearMonto(String texto) {
  final limpio = texto.replaceAll(',', '.').trim();
  return double.tryParse(limpio);
}

Future<DateTime?> _elegirFecha(
  BuildContext context,
  DateTime inicial,
) {
  return showDatePicker(
    context: context,
    initialDate: inicial,
    firstDate: DateTime(2020),
    lastDate: DateTime(2035),
  );
}

Widget _campoFecha({
  required String etiqueta,
  required DateTime fecha,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    child: InputDecorator(
      decoration: InputDecoration(labelText: etiqueta),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(formatoFecha(fecha)),
          const Icon(Icons.calendar_today, size: 20),
        ],
      ),
    ),
  );
}

// ---------------- Suscripción ----------------

class AddSubscriptionScreen extends StatefulWidget {
  static const String ruta = '/agregar-suscripcion';

  const AddSubscriptionScreen({super.key});

  @override
  State<AddSubscriptionScreen> createState() =>
      _AddSubscriptionScreenState();
}

class _AddSubscriptionScreenState extends State<AddSubscriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _costoCtrl = TextEditingController();
  String _ciclo = 'mensual';
  String _categoria = categoriasSuscripcion.first;
  DateTime _proximoPago = DateTime.now();
  int _color = coloresDisponibles.first;
  Subscription? _editando;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_editando != null) return;
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is Subscription) {
      _editando = arg;
      _nombreCtrl.text = arg.nombre;
      _costoCtrl.text = arg.costo.toStringAsFixed(0);
      _ciclo = arg.ciclo;
      _categoria = arg.categoria;
      _proximoPago = arg.proximoPago;
      _color = arg.color;
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _costoCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final prov = context.read<AppProvider>();
    final costo = _parsearMonto(_costoCtrl.text)!;
    if (_editando != null) {
      await prov.editarSuscripcion(
        _editando!.copyWith(
          nombre: _nombreCtrl.text.trim(),
          costo: costo,
          ciclo: _ciclo,
          diaCobro: _proximoPago.day,
          proximoPago: _proximoPago,
          categoria: _categoria,
          color: _color,
        ),
      );
    } else {
      await prov.agregarSuscripcion(
        Subscription(
          id: nuevoId(),
          nombre: _nombreCtrl.text.trim(),
          costo: costo,
          ciclo: _ciclo,
          diaCobro: _proximoPago.day,
          proximoPago: _proximoPago,
          categoria: _categoria,
          color: _color,
        ),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _editando == null ? 'Agregar suscripción' : 'Editar suscripción',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nombreCtrl,
              decoration: const InputDecoration(labelText: 'Nombre'),
              textCapitalization: TextCapitalization.words,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Escribe un nombre'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _costoCtrl,
              decoration: const InputDecoration(
                labelText: 'Costo (MXN)',
                prefixText: r'$ ',
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                final monto = v == null ? null : _parsearMonto(v);
                if (monto == null) return 'Escribe un costo válido';
                if (monto <= 0) return 'El costo debe ser mayor a 0';
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _ciclo,
              decoration: const InputDecoration(labelText: 'Ciclo'),
              items: ciclos
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _ciclo = v);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _categoria,
              decoration:
                  const InputDecoration(labelText: 'Categoría'),
              items: categoriasSuscripcion
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _categoria = v);
              },
            ),
            const SizedBox(height: 12),
            _campoFecha(
              etiqueta: 'Próximo pago',
              fecha: _proximoPago,
              onTap: () async {
                final f = await _elegirFecha(context, _proximoPago);
                if (f != null) setState(() => _proximoPago = f);
              },
            ),
            const SizedBox(height: 16),
            const Text('Color'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: coloresDisponibles.map((c) {
                final seleccionado = c == _color;
                return GestureDetector(
                  onTap: () => setState(() => _color = c),
                  child: CircleAvatar(
                    backgroundColor: Color(c),
                    child: seleccionado
                        ? const Icon(Icons.check, color: Colors.white)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _guardar,
              child: const Text('Guardar suscripción'),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- Compra a plazos ----------------

class AddInstallmentScreen extends StatefulWidget {
  static const String ruta = '/agregar-plazo';

  const AddInstallmentScreen({super.key});

  @override
  State<AddInstallmentScreen> createState() => _AddInstallmentScreenState();
}

class _AddInstallmentScreenState extends State<AddInstallmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _totalCtrl = TextEditingController();
  final _cuotasCtrl = TextEditingController();
  final _tiendaCtrl = TextEditingController();
  DateTime _fechaInicio = DateTime.now();

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _totalCtrl.dispose();
    _cuotasCtrl.dispose();
    _tiendaCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final total = _parsearMonto(_totalCtrl.text)!;
    final cuotas = int.parse(_cuotasCtrl.text.trim());
    final prov = context.read<AppProvider>();
    await prov.agregarPlazo(
      InstallmentPurchase(
        id: nuevoId(),
        nombre: _nombreCtrl.text.trim(),
        total: total,
        cuotasTotales: cuotas,
        montoCuota: total / cuotas,
        fechaInicio: _fechaInicio,
        tienda: _tiendaCtrl.text.trim(),
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Agregar compra a plazos')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nombreCtrl,
              decoration: const InputDecoration(labelText: 'Nombre'),
              textCapitalization: TextCapitalization.words,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Escribe un nombre'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _totalCtrl,
              decoration: const InputDecoration(
                labelText: 'Total (MXN)',
                prefixText: r'$ ',
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                final monto = v == null ? null : _parsearMonto(v);
                if (monto == null) return 'Escribe un total válido';
                if (monto <= 0) return 'El total debe ser mayor a 0';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _cuotasCtrl,
              decoration: const InputDecoration(
                labelText: 'Número de cuotas',
              ),
              keyboardType: TextInputType.number,
              validator: (v) {
                final n = int.tryParse(v?.trim() ?? '');
                if (n == null) return 'Escribe un número válido';
                if (n < 1) return 'Debe ser al menos 1 cuota';
                if (n > 60) return 'Máximo 60 cuotas';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _tiendaCtrl,
              decoration: const InputDecoration(
                labelText: 'Tienda (opcional)',
              ),
            ),
            const SizedBox(height: 12),
            _campoFecha(
              etiqueta: 'Fecha de inicio',
              fecha: _fechaInicio,
              onTap: () async {
                final f = await _elegirFecha(context, _fechaInicio);
                if (f != null) setState(() => _fechaInicio = f);
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _guardar,
              child: const Text('Guardar compra'),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- Gasto compartido ----------------

class AddSharedExpenseScreen extends StatefulWidget {
  static const String ruta = '/agregar-gasto-compartido';

  const AddSharedExpenseScreen({super.key});

  @override
  State<AddSharedExpenseScreen> createState() =>
      _AddSharedExpenseScreenState();
}

class _AddSharedExpenseScreenState
    extends State<AddSharedExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloCtrl = TextEditingController();
  final _montoCtrl = TextEditingController();
  String _pagadoPor = 'Yo';
  String _categoria = categoriasGasto.first;
  DateTime _fecha = DateTime.now();
  final Set<String> _participantes = {'Yo'};

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _montoCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_participantes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Elige al menos una persona participante'),
        ),
      );
      return;
    }
    if (!_participantes.contains(_pagadoPor)) {
      _participantes.add(_pagadoPor);
    }
    final monto = _parsearMonto(_montoCtrl.text)!;
    final participantes = _participantes.toList()..sort();
    final prov = context.read<AppProvider>();
    await prov.agregarGastoCompartido(
      SharedExpense(
        id: nuevoId(),
        titulo: _tituloCtrl.text.trim(),
        montoTotal: monto,
        pagadoPor: _pagadoPor,
        participantes: participantes,
        reparto: SharedExpense.repartoEquitativo(participantes, monto),
        fecha: _fecha,
        categoria: _categoria,
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AppProvider>();
    final nombres = prov.personas.map((p) => p.nombre).toList();
    if (!nombres.contains(_pagadoPor) && nombres.isNotEmpty) {
      _pagadoPor = nombres.first;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Agregar gasto compartido')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _tituloCtrl,
              decoration: const InputDecoration(labelText: 'Título'),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Escribe un título'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _montoCtrl,
              decoration: const InputDecoration(
                labelText: 'Monto total (MXN)',
                prefixText: r'$ ',
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                final monto = v == null ? null : _parsearMonto(v);
                if (monto == null) return 'Escribe un monto válido';
                if (monto <= 0) return 'El monto debe ser mayor a 0';
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _pagadoPor,
              decoration:
                  const InputDecoration(labelText: 'Pagado por'),
              items: nombres
                  .map((n) => DropdownMenuItem(value: n, child: Text(n)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _pagadoPor = v);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _categoria,
              decoration:
                  const InputDecoration(labelText: 'Categoría'),
              items: categoriasGasto
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _categoria = v);
              },
            ),
            const SizedBox(height: 12),
            _campoFecha(
              etiqueta: 'Fecha',
              fecha: _fecha,
              onTap: () async {
                final f = await _elegirFecha(context, _fecha);
                if (f != null) setState(() => _fecha = f);
              },
            ),
            const SizedBox(height: 16),
            const Text('Participantes (reparto equitativo)'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: nombres.map((nombre) {
                final seleccionado =
                    _participantes.contains(nombre);
                return FilterChip(
                  label: Text(nombre),
                  selected: seleccionado,
                  onSelected: (sel) {
                    setState(() {
                      if (sel) {
                        _participantes.add(nombre);
                      } else {
                        _participantes.remove(nombre);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _guardar,
              child: const Text('Guardar gasto'),
            ),
          ],
        ),
      ),
    );
  }
}

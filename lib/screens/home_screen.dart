import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../widgets/widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AppProvider>();
    if (!prov.cargado) {
      return const Center(child: CircularProgressIndicator());
    }
    final proximos = prov.proximosPagos.take(5).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        StatCard(
          titulo: 'Total mensual en suscripciones',
          valor: formatoMoneda(prov.totalMensualSuscripciones),
          subtitulo:
              '${prov.suscripciones.where((s) => s.activa).length} suscripciones activas',
          icono: Icons.subscriptions,
          color: const Color(0xFF2ECC71),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: StatCard(
                titulo: 'Te deben',
                valor: formatoMoneda(prov.totalMeDeben),
                icono: Icons.arrow_downward,
                color: Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCard(
                titulo: 'Debes',
                valor: formatoMoneda(prov.totalDebo),
                icono: Icons.arrow_upward,
                color: Colors.red,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        StatCard(
          titulo: 'Restante en plazos',
          valor: formatoMoneda(prov.totalRestantePlazos),
          subtitulo:
              'Pagado ${formatoMoneda(prov.totalPagadoPlazos)} de ${prov.plazos.length} compras',
          icono: Icons.credit_card,
          color: const Color(0xFF3498DB),
        ),
        const SizedBox(height: 12),
        StatCard(
          titulo: 'Próximos cobros (7 días)',
          valor: formatoMoneda(prov.totalProximos7Dias),
          icono: Icons.calendar_today,
          color: Colors.orange,
        ),
        const SizedBox(height: 24),
        Text(
          'Próximos pagos',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        if (proximos.isEmpty)
          const EmptyState(
            icono: Icons.event_available,
            titulo: 'Sin próximos pagos',
            mensaje: 'No tienes suscripciones activas por ahora.',
          )
        else
          ...proximos.map((s) {
            final dias = s.proximoPago.difference(DateTime.now()).inDays;
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Color(s.color),
                  child: Text(
                    s.nombre.isNotEmpty ? s.nombre[0] : '?',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text(s.nombre),
                subtitle: Text(
                  '${formatoMoneda(s.costo)} • ${s.ciclo} • ${formatoFecha(s.proximoPago)}',
                ),
                trailing: Text(
                  dias <= 0 ? 'Hoy' : 'en $dias días',
                  style: TextStyle(
                    color: dias <= 3 ? Colors.red : Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}

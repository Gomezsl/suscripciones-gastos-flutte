import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../widgets/widgets.dart';
import 'add_edit_screens.dart';

class SharedScreen extends StatelessWidget {
  const SharedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AppProvider>();
    if (!prov.cargado) {
      return const Center(child: CircularProgressIndicator());
    }
    final balances = prov.balancesPorPersona;
    final gastos = [...prov.gastosCompartidos]
      ..sort((a, b) => b.fecha.compareTo(a.fecha));

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Balances por persona',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          if (balances.isEmpty)
            const Text('Agrega personas y gastos para ver balances.')
          else
            ...balances.entries.map((entry) {
              final valor = entry.value;
              final esPositivo = valor > 0.01;
              final esNegativo = valor < -0.01;
              final texto = esPositivo
                  ? 'Le deben ${formatoMoneda(valor)}'
                  : esNegativo
                      ? 'Debe ${formatoMoneda(-valor)}'
                      : 'En paz';
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: esPositivo
                        ? Colors.green
                        : esNegativo
                            ? Colors.red
                            : Colors.grey,
                    child: Text(
                      entry.key.isNotEmpty ? entry.key[0] : '?',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(entry.key),
                  subtitle: Text(texto),
                  trailing: (esPositivo || esNegativo) &&
                          entry.key != 'Yo'
                      ? TextButton(
                          onPressed: () =>
                              prov.saldarDeudaCon(entry.key),
                          child: const Text('Saldar'),
                        )
                      : null,
                ),
              );
            }),
          const SizedBox(height: 24),
          Text(
            'Gastos compartidos',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          if (gastos.isEmpty)
            const EmptyState(
              icono: Icons.group,
              titulo: 'Sin gastos compartidos',
              mensaje: 'Agrega un gasto compartido con el botón +.',
            )
          else
            ...gastos.map((g) {
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.receipt_long),
                  title: Text(g.titulo),
                  subtitle: Text(
                    '${formatoMoneda(g.montoTotal)} • Pagó ${g.pagadoPor}\n${formatoFecha(g.fecha)} • ${g.participantes.join(', ')}',
                  ),
                  isThreeLine: true,
                  trailing: g.saldado
                      ? const Chip(label: Text('Saldado'))
                      : TextButton(
                          onPressed: () => prov.saldarGasto(g),
                          child: const Text('Saldar'),
                        ),
                  onLongPress: () => prov.eliminarGastoCompartido(g.id),
                ),
              );
            }),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context)
            .pushNamed(AddSharedExpenseScreen.ruta),
        tooltip: 'Agregar gasto compartido',
        child: const Icon(Icons.add),
      ),
    );
  }
}

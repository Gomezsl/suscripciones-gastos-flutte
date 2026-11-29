import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../widgets/widgets.dart';
import 'add_edit_screens.dart';

class InstallmentsScreen extends StatelessWidget {
  const InstallmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AppProvider>();
    if (!prov.cargado) {
      return const Center(child: CircularProgressIndicator());
    }
    final lista = prov.plazos;

    return Scaffold(
      body: lista.isEmpty
          ? const EmptyState(
              icono: Icons.credit_card,
              titulo: 'Sin compras a plazos',
              mensaje: 'Agrega una compra a plazos con el botón +.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: lista.length,
              itemBuilder: (context, i) {
                final p = lista[i];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                p.nombre,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium,
                              ),
                            ),
                            if (p.terminada)
                              const Chip(
                                label: Text('Pagada'),
                                backgroundColor: Colors.green,
                              ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => prov.eliminarPlazo(p.id),
                            ),
                          ],
                        ),
                        if (p.tienda.isNotEmpty)
                          Text(
                            p.tienda,
                            style:
                                Theme.of(context).textTheme.bodySmall,
                          ),
                        const SizedBox(height: 8),
                        Text(
                          'Cuota ${p.cuotasPagadas} de ${p.cuotasTotales} • ${formatoMoneda(p.montoCuota)} por cuota',
                        ),
                        const SizedBox(height: 8),
                        ProgressBar(progreso: p.progreso),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Pagado: ${formatoMoneda(p.pagado)}'),
                            Text(
                              'Restante: ${formatoMoneda(p.restante)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton.icon(
                            onPressed: p.terminada
                                ? null
                                : () => prov.pagarCuota(p),
                            icon: const Icon(Icons.payments),
                            label: const Text('Pagar cuota'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context)
            .pushNamed(AddInstallmentScreen.ruta),
        tooltip: 'Agregar compra a plazos',
        child: const Icon(Icons.add),
      ),
    );
  }
}

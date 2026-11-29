import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../widgets/widgets.dart';
import 'add_edit_screens.dart';

class SubscriptionsScreen extends StatelessWidget {
  const SubscriptionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AppProvider>();
    if (!prov.cargado) {
      return const Center(child: CircularProgressIndicator());
    }
    final lista = [...prov.suscripciones]
      ..sort((a, b) => a.proximoPago.compareTo(b.proximoPago));

    return Scaffold(
      body: lista.isEmpty
          ? const EmptyState(
              icono: Icons.subscriptions,
              titulo: 'Sin suscripciones',
              mensaje: 'Agrega tu primera suscripción con el botón +.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: lista.length,
              itemBuilder: (context, i) {
                final s = lista[i];
                return Dismissible(
                  key: ValueKey(s.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  confirmDismiss: (_) async {
                    return await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Eliminar suscripción'),
                            content:
                                Text('¿Eliminar ${s.nombre} para siempre?'),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(ctx).pop(false),
                                child: const Text('Cancelar'),
                              ),
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(ctx).pop(true),
                                child: const Text('Eliminar'),
                              ),
                            ],
                          ),
                        ) ??
                        false;
                  },
                  onDismissed: (_) =>
                      prov.eliminarSuscripcion(s.id),
                  child: Card(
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
                        '${formatoMoneda(s.costo)} • ${s.ciclo}\nPróximo pago: ${formatoFecha(s.proximoPago)}',
                      ),
                      isThreeLine: true,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.check_circle_outline),
                            tooltip: 'Marcar pagada',
                            onPressed: s.activa
                                ? () => prov.marcarPagada(s)
                                : null,
                          ),
                          Switch(
                            value: s.activa,
                            onChanged: (v) =>
                                prov.cambiarActiva(s, v),
                          ),
                        ],
                      ),
                      onTap: () {
                        Navigator.of(context).pushNamed(
                          AddSubscriptionScreen.ruta,
                          arguments: s,
                        );
                      },
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context)
            .pushNamed(AddSubscriptionScreen.ruta),
        tooltip: 'Agregar suscripción',
        child: const Icon(Icons.add),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../servicios/servicio_api.dart';

class DetalleOrden extends StatefulWidget {
  const DetalleOrden({super.key, required this.ordenId});

  final int ordenId;

  @override
  State<DetalleOrden> createState() => _DetalleOrdenState();
}

class _DetalleOrdenState extends State<DetalleOrden> {
  final _api = ServicioApi();
  late Future<Map<String, dynamic>> _carga;
  bool _actualizando = false;

  @override
  void initState() {
    super.initState();
    _carga = _api.consultar('consultas/ordenes/${widget.ordenId}/detalle');
  }

  Future<void> _cambiarEstado(String estado) async {
    setState(() => _actualizando = true);
    try {
      await _api.actualizar('ordenes', widget.ordenId, {'estado': estado});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La orden se actualizó.')),
      );
      Navigator.pop(context, true);
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) setState(() => _actualizando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Orden #${widget.ordenId}')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _carga,
        builder: (context, estado) {
          if (estado.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (estado.hasError || estado.data == null) {
            return const Center(
              child: Text('No se pudo consultar el detalle de la orden.'),
            );
          }

          final orden = estado.data!['datos'] as Map<String, dynamic>;
          final servicios = orden['servicios'] as List<dynamic>? ?? [];
          final repuestos = orden['repuestos'] as List<dynamic>? ?? [];
          final estadoOrden = '${orden['estado']}';

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${orden['placa']} • ${orden['marca']} ${orden['modelo']}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text('Cliente: ${orden['cliente']}'),
                      Text('Mecánico: ${orden['mecanico'] ?? 'Sin asignar'}'),
                      Text('Estado: $estadoOrden'),
                      Text('Problema: ${orden['descripcion_problema']}'),
                      Text('Fecha de ingreso: ${orden['fecha_ingreso']}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text('Servicios', style: Theme.of(context).textTheme.titleMedium),
              ...servicios.map(
                (dato) => ListTile(
                  leading: const Icon(Icons.build_outlined),
                  title: Text('${dato['nombre']}'),
                  subtitle: Text('Cantidad: ${dato['cantidad']}'),
                  trailing: Text('${dato['subtotal']}'),
                ),
              ),
              Text('Repuestos', style: Theme.of(context).textTheme.titleMedium),
              ...repuestos.map(
                (dato) => ListTile(
                  leading: const Icon(Icons.inventory_2_outlined),
                  title: Text('${dato['nombre']}'),
                  subtitle: Text('Cantidad: ${dato['cantidad']}'),
                  trailing: Text('${dato['subtotal']}'),
                ),
              ),
              Card(
                child: ListTile(
                  title: const Text('Costo total'),
                  trailing: Text('${orden['costo_total']}'),
                ),
              ),
              if (estadoOrden == 'pendiente')
                FilledButton(
                  onPressed: _actualizando
                      ? null
                      : () => _cambiarEstado('en_proceso'),
                  child: const Text('Iniciar atención'),
                ),
            ],
          );
        },
      ),
    );
  }
}

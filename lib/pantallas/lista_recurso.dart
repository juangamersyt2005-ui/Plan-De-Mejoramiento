import 'package:flutter/material.dart';

import '../servicios/servicio_api.dart';
import 'detalle_orden.dart';
import 'formulario_motocicleta.dart';
import 'formulario_recurso.dart';

class ListaRecurso extends StatefulWidget {
  const ListaRecurso({super.key, required this.recurso});

  final String recurso;

  @override
  State<ListaRecurso> createState() => _ListaRecursoState();
}

class _ListaRecursoState extends State<ListaRecurso> {
  final ServicioApi _api = ServicioApi();
  late Future<List<Map<String, dynamic>>> _carga;
  bool _eliminando = false;

  @override
  void initState() {
    super.initState();
    _carga = _api.listar(widget.recurso);
  }

  void _recargar() {
    setState(() {
      _carga = _api.listar(widget.recurso);
    });
  }

  Future<void> _abrirFormulario([Map<String, dynamic>? registro]) async {
    final esMoto = widget.recurso == 'motocicletas';
    final guardado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => esMoto
            ? FormularioMotocicleta(motocicleta: registro)
            : FormularioRecurso(recurso: widget.recurso, registro: registro),
      ),
    );
    if (guardado == true) _recargar();
  }

  Future<void> _abrirOrden(Map<String, dynamic> orden) async {
    final cambio = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            DetalleOrden(ordenId: (orden['id_orden'] as num).toInt()),
      ),
    );
    if (cambio == true) _recargar();
  }

  int _identificador(Map<String, dynamic> dato) {
    final campo = switch (widget.recurso) {
      'clientes' => 'id_cliente',
      'motocicletas' => 'id_motocicleta',
      'ordenes' => 'id_orden',
      'servicios' => 'id_servicio',
      'repuestos' => 'id_repuesto',
      _ => 'id',
    };
    return (dato[campo] as num).toInt();
  }

  String _titulo(Map<String, dynamic> dato) {
    switch (widget.recurso) {
      case 'clientes':
        return '${dato['nombre'] ?? 'Cliente'}';
      case 'motocicletas':
        return '${dato['placa'] ?? 'Moto'}';
      case 'ordenes':
        return 'Orden #${dato['id_orden']}';
      case 'servicios':
        return '${dato['nombre'] ?? 'Servicio'}';
      case 'repuestos':
        return '${dato['nombre'] ?? 'Repuesto'}';
      default:
        return 'Registro';
    }
  }

  String _subtitulo(Map<String, dynamic> dato) {
    switch (widget.recurso) {
      case 'clientes':
        return 'Documento: ${dato['documento'] ?? '-'} · Teléfono: ${dato['telefono'] ?? '-'}';
      case 'motocicletas':
        return '${dato['marca'] ?? ''} ${dato['modelo'] ?? ''} · Cliente #${dato['id_cliente']}';
      case 'ordenes':
        return '${dato['estado'] ?? ''} · ${dato['descripcion_problema'] ?? ''}';
      case 'servicios':
        return 'Precio: ${dato['precio'] ?? 0} · ${dato['activo'] == false ? 'Inactivo' : 'Activo'}';
      case 'repuestos':
        return 'Código: ${dato['codigo'] ?? '-'} · Existencias: ${dato['stock'] ?? 0}';
      default:
        return '';
    }
  }

  String get _nombreRecurso {
    switch (widget.recurso) {
      case 'clientes':
        return 'cliente';
      case 'motocicletas':
        return 'motocicleta';
      case 'ordenes':
        return 'orden';
      case 'servicios':
        return 'servicio';
      case 'repuestos':
        return 'repuesto';
      default:
        return 'registro';
    }
  }

  Future<void> _eliminar(Map<String, dynamic> dato) async {
    if (widget.recurso == 'ordenes' && dato['estado'] == 'cerrada') {
      _mostrarMensaje('Una orden cerrada no se puede eliminar.');
      return;
    }

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Eliminar $_nombreRecurso'),
        content: Text(
          '¿Quieres eliminar ${_titulo(dato)}? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;

    setState(() => _eliminando = true);
    try {
      await _api.eliminar(widget.recurso, _identificador(dato));
      if (!mounted) return;
      _mostrarMensaje('Se eliminó el $_nombreRecurso.');
      _recargar();
    } catch (error) {
      _mostrarMensaje(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _eliminando = false);
    }
  }

  void _mostrarMensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _carga,
        builder: (context, estado) {
          if (estado.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (estado.hasError) {
            return _mensaje(
              'No se pudo cargar la información. Revisa la conexión a Internet e inténtalo de nuevo.',
            );
          }

          final datos = estado.data ?? [];
          if (datos.isEmpty) return _mensaje('Todavía no hay registros.');

          return RefreshIndicator(
            onRefresh: () async => _recargar(),
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: datos.length,
              separatorBuilder: (context, indice) => const SizedBox(height: 8),
              itemBuilder: (context, indice) {
                final dato = datos[indice];
                final ordenCerrada =
                    widget.recurso == 'ordenes' && dato['estado'] == 'cerrada';
                return Card(
                  child: ListTile(
                    title: Text(_titulo(dato)),
                    subtitle: Text(_subtitulo(dato)),
                    isThreeLine: widget.recurso == 'ordenes',
                    onTap: widget.recurso == 'ordenes'
                        ? () => _abrirOrden(dato)
                        : null,
                    trailing: _eliminando
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: ordenCerrada
                                    ? 'La orden cerrada no se puede editar'
                                    : 'Editar $_nombreRecurso',
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: ordenCerrada
                                    ? null
                                    : () => _abrirFormulario(dato),
                              ),
                              IconButton(
                                tooltip: 'Eliminar $_nombreRecurso',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _eliminar(dato),
                              ),
                            ],
                          ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: Text('Agregar $_nombreRecurso'),
      ),
    );
  }

  Widget _mensaje(String texto) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(texto, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _recargar,
              icon: const Icon(Icons.refresh),
              label: const Text('Volver a cargar'),
            ),
          ],
        ),
      ),
    );
  }
}

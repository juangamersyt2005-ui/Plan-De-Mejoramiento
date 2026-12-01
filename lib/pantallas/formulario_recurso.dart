import 'package:flutter/material.dart';

import '../servicios/servicio_api.dart';

class FormularioRecurso extends StatefulWidget {
  const FormularioRecurso({super.key, required this.recurso, this.registro});

  final String recurso;
  final Map<String, dynamic>? registro;

  @override
  State<FormularioRecurso> createState() => _FormularioRecursoState();
}

class _FormularioRecursoState extends State<FormularioRecurso> {
  final _formulario = GlobalKey<FormState>();
  final _api = ServicioApi();
  final Map<String, TextEditingController> _campos = {};

  List<Map<String, dynamic>> _motocicletas = [];
  List<Map<String, dynamic>> _mecanicos = [];
  int? _motocicletaSeleccionada;
  int? _mecanicoSeleccionado;
  String _estadoOrden = 'pendiente';
  bool _servicioActivo = true;
  bool _cargandoOpciones = false;
  bool _guardando = false;

  bool get _esEdicion => widget.registro != null;
  bool get _esOrden => widget.recurso == 'ordenes';

  @override
  void initState() {
    super.initState();
    for (final campo in _camposDeTexto) {
      _campos[campo] = TextEditingController(
        text: '${widget.registro?[campo] ?? ''}',
      );
    }

    final registro = widget.registro;
    if (registro != null) {
      _motocicletaSeleccionada = (registro['id_motocicleta'] as num?)?.toInt();
      _mecanicoSeleccionado = (registro['id_mecanico'] as num?)?.toInt();
      _estadoOrden = '${registro['estado'] ?? 'pendiente'}';
      _servicioActivo = registro['activo'] == null
          ? true
          : _estaActivo(registro['activo']);
    }
    if (_esOrden) _cargarOpcionesDeOrden();
  }

  List<String> get _camposDeTexto {
    switch (widget.recurso) {
      case 'clientes':
        return ['nombre', 'documento', 'telefono', 'correo', 'direccion'];
      case 'ordenes':
        return ['descripcion_problema', 'observaciones'];
      case 'servicios':
        return ['nombre', 'descripcion', 'precio'];
      case 'repuestos':
        return ['codigo', 'nombre', 'descripcion', 'stock', 'precio_unitario'];
      default:
        return [];
    }
  }

  String get _titulo {
    final accion = _esEdicion ? 'Editar' : 'Crear';
    switch (widget.recurso) {
      case 'clientes':
        return '$accion cliente';
      case 'ordenes':
        return '$accion orden';
      case 'servicios':
        return '$accion servicio';
      case 'repuestos':
        return '$accion repuesto';
      default:
        return '$accion registro';
    }
  }

  Future<void> _cargarOpcionesDeOrden() async {
    setState(() => _cargandoOpciones = true);
    try {
      final resultados = await Future.wait([
        _api.listar('motocicletas'),
        _api.listar('mecanicos'),
      ]);
      if (!mounted) return;
      setState(() {
        _motocicletas = resultados[0];
        _mecanicos = resultados[1]
            .where((mecanico) => _estaActivo(mecanico['activo']))
            .toList();
        _cargandoOpciones = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _cargandoOpciones = false);
    }
  }

  @override
  void dispose() {
    for (final controlador in _campos.values) {
      controlador.dispose();
    }
    super.dispose();
  }

  String _etiqueta(String campo) {
    const etiquetas = {
      'nombre': 'Nombre',
      'documento': 'Documento',
      'telefono': 'Teléfono',
      'correo': 'Correo electrónico',
      'direccion': 'Dirección',
      'descripcion_problema': 'Problema reportado',
      'observaciones': 'Observaciones',
      'descripcion': 'Descripción',
      'precio': 'Precio',
      'codigo': 'Código',
      'stock': 'Existencias',
      'precio_unitario': 'Precio por unidad',
    };
    return etiquetas[campo] ?? campo;
  }

  bool _esObligatorio(String campo) {
    if (widget.recurso == 'clientes') {
      return campo == 'nombre' || campo == 'documento';
    }
    if (_esOrden) return campo == 'descripcion_problema';
    if (widget.recurso == 'servicios') {
      return campo == 'nombre' || campo == 'precio';
    }
    return campo == 'codigo' ||
        campo == 'nombre' ||
        campo == 'stock' ||
        campo == 'precio_unitario';
  }

  bool _esEntero(String campo) => campo == 'stock';

  bool _esNumero(String campo) =>
      campo == 'precio' || campo == 'precio_unitario';

  bool _estaActivo(dynamic valor) =>
      valor == true || valor == 1 || valor == '1';

  String? _validarCampo(String campo, String? valor) {
    final texto = valor?.trim() ?? '';
    if (_esObligatorio(campo) && texto.isEmpty) {
      return 'Este campo es obligatorio.';
    }
    if (texto.isEmpty) return null;
    if (_esEntero(campo) && int.tryParse(texto) == null) {
      return 'Escribe un número entero.';
    }
    if (_esNumero(campo) && double.tryParse(texto) == null) {
      return 'Escribe un número válido.';
    }
    if ((_esEntero(campo) || _esNumero(campo)) &&
        (double.tryParse(texto) ?? 0) < 0) {
      return 'El valor no puede ser negativo.';
    }
    return null;
  }

  Widget _campo(String campo) {
    final numerico = _esEntero(campo) || _esNumero(campo);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: _campos[campo],
        keyboardType: numerico
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        maxLines: campo == 'descripcion_problema' || campo == 'observaciones'
            ? 3
            : 1,
        decoration: InputDecoration(
          labelText: _etiqueta(campo),
          border: const OutlineInputBorder(),
        ),
        validator: (valor) => _validarCampo(campo, valor),
      ),
    );
  }

  Widget _selectorDeMotocicleta() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DropdownButtonFormField<int>(
        initialValue: _motocicletaSeleccionada,
        decoration: const InputDecoration(
          labelText: 'Motocicleta',
          border: OutlineInputBorder(),
        ),
        items: _motocicletas.map((moto) {
          final id = (moto['id_motocicleta'] as num).toInt();
          return DropdownMenuItem(
            value: id,
            child: Text(
              '${moto['placa']} · ${moto['marca']} ${moto['modelo']}',
            ),
          );
        }).toList(),
        onChanged: (id) => setState(() => _motocicletaSeleccionada = id),
        validator: (id) => id == null ? 'Selecciona una motocicleta.' : null,
      ),
    );
  }

  Widget _selectorDeMecanico() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DropdownButtonFormField<int?>(
        initialValue: _mecanicoSeleccionado,
        decoration: const InputDecoration(
          labelText: 'Mecánico',
          border: OutlineInputBorder(),
        ),
        hint: const Text('Sin asignar'),
        items: [
          const DropdownMenuItem<int?>(value: null, child: Text('Sin asignar')),
          ..._mecanicos.map((mecanico) {
            final id = (mecanico['id_mecanico'] as num).toInt();
            return DropdownMenuItem<int?>(
              value: id,
              child: Text('${mecanico['nombre']}'),
            );
          }),
        ],
        onChanged: (id) => setState(() => _mecanicoSeleccionado = id),
      ),
    );
  }

  Widget _selectorEstado() {
    final estados = _esEdicion && _estadoOrden == 'en_proceso'
        ? const ['en_proceso', 'cerrada']
        : const ['pendiente', 'en_proceso'];
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DropdownButtonFormField<String>(
        initialValue: _estadoOrden,
        decoration: const InputDecoration(
          labelText: 'Estado',
          border: OutlineInputBorder(),
        ),
        items: estados.map((estado) {
          final texto = switch (estado) {
            'pendiente' => 'Pendiente',
            'en_proceso' => 'En proceso',
            _ => 'Cerrada',
          };
          return DropdownMenuItem(value: estado, child: Text(texto));
        }).toList(),
        onChanged: (estado) {
          if (estado != null) setState(() => _estadoOrden = estado);
        },
      ),
    );
  }

  Widget _selectorActivo() {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('Servicio disponible'),
      value: _servicioActivo,
      onChanged: (activo) => setState(() => _servicioActivo = activo),
    );
  }

  Map<String, dynamic> _crearDatos() {
    final datos = <String, dynamic>{};
    for (final campo in _camposDeTexto) {
      final texto = _campos[campo]!.text.trim();
      if (campo == 'stock') {
        datos[campo] = int.tryParse(texto);
      } else if (campo == 'precio' || campo == 'precio_unitario') {
        datos[campo] = double.tryParse(texto);
      } else {
        datos[campo] = texto.isEmpty ? null : texto;
      }
    }

    if (_esOrden) {
      datos['id_motocicleta'] = _motocicletaSeleccionada;
      datos['id_mecanico'] = _mecanicoSeleccionado;
      datos['estado'] = _estadoOrden;
    }
    if (widget.recurso == 'servicios') datos['activo'] = _servicioActivo;
    return datos;
  }

  Future<void> _guardar() async {
    if (!_formulario.currentState!.validate()) return;
    if (_esOrden && _motocicletaSeleccionada == null) {
      _mostrarMensaje('Selecciona una motocicleta.');
      return;
    }

    setState(() => _guardando = true);
    try {
      final datos = _crearDatos();
      if (_esEdicion) {
        final id = _identificador(widget.registro!);
        await _api.actualizar(widget.recurso, id, datos);
      } else {
        await _api.crear(widget.recurso, datos);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      _mostrarMensaje(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  int _identificador(Map<String, dynamic> registro) {
    final campo = switch (widget.recurso) {
      'clientes' => 'id_cliente',
      'ordenes' => 'id_orden',
      'servicios' => 'id_servicio',
      'repuestos' => 'id_repuesto',
      _ => 'id',
    };
    return (registro[campo] as num).toInt();
  }

  void _mostrarMensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    final cargando = _esOrden && _cargandoOpciones;
    return Scaffold(
      appBar: AppBar(title: Text(_titulo)),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formulario,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (_esOrden) ...[
                    _selectorDeMotocicleta(),
                    _selectorDeMecanico(),
                  ],
                  ..._camposDeTexto.map(_campo),
                  if (_esOrden) _selectorEstado(),
                  if (widget.recurso == 'servicios') _selectorActivo(),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _guardando ? null : _guardar,
                    icon: _guardando
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(_guardando ? 'Guardando...' : 'Guardar'),
                  ),
                  if (_esOrden && _motocicletas.isEmpty) ...[
                    const SizedBox(height: 12),
                    const Text(
                      'Registra una motocicleta antes de crear una orden.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

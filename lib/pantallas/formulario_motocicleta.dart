import 'package:flutter/material.dart';

import '../servicios/servicio_api.dart';

class FormularioMotocicleta extends StatefulWidget {
  const FormularioMotocicleta({super.key, this.motocicleta});

  final Map<String, dynamic>? motocicleta;

  @override
  State<FormularioMotocicleta> createState() => _FormularioMotocicletaState();
}

class _FormularioMotocicletaState extends State<FormularioMotocicleta> {
  final _formulario = GlobalKey<FormState>();
  final _api = ServicioApi();
  final _placa = TextEditingController();
  final _marca = TextEditingController();
  final _modelo = TextEditingController();
  final _anio = TextEditingController();
  final _cilindraje = TextEditingController();
  final _kilometraje = TextEditingController();

  List<Map<String, dynamic>> _clientes = [];
  int? _clienteSeleccionado;
  bool _cargandoClientes = true;
  bool _guardando = false;

  bool get _esEdicion => widget.motocicleta != null;

  @override
  void initState() {
    super.initState();
    final moto = widget.motocicleta;
    if (moto != null) {
      _placa.text = '${moto['placa'] ?? ''}';
      _marca.text = '${moto['marca'] ?? ''}';
      _modelo.text = '${moto['modelo'] ?? ''}';
      _anio.text = '${moto['anio'] ?? ''}';
      _cilindraje.text = '${moto['cilindraje'] ?? ''}';
      _kilometraje.text = '${moto['kilometraje'] ?? ''}';
      _clienteSeleccionado = (moto['id_cliente'] as num?)?.toInt();
    }
    _cargarClientes();
  }

  Future<void> _cargarClientes() async {
    try {
      final clientes = await _api.listar('clientes');
      if (!mounted) return;
      setState(() {
        _clientes = clientes;
        _cargandoClientes = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _cargandoClientes = false);
    }
  }

  @override
  void dispose() {
    _placa.dispose();
    _marca.dispose();
    _modelo.dispose();
    _anio.dispose();
    _cilindraje.dispose();
    _kilometraje.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formulario.currentState!.validate()) return;
    if (_clienteSeleccionado == null) {
      _mostrarMensaje('Selecciona el cliente de la motocicleta.');
      return;
    }

    setState(() => _guardando = true);
    final datos = <String, dynamic>{
      'id_cliente': _clienteSeleccionado,
      'placa': _placa.text.trim().toUpperCase(),
      'marca': _marca.text.trim(),
      'modelo': _modelo.text.trim(),
      'anio': int.tryParse(_anio.text),
      'cilindraje': int.tryParse(_cilindraje.text),
      'kilometraje': int.tryParse(_kilometraje.text) ?? 0,
    }..removeWhere((campo, valor) => valor == null);

    try {
      if (_esEdicion) {
        final id = (widget.motocicleta!['id_motocicleta'] as num).toInt();
        await _api.actualizar('motocicletas', id, datos);
      } else {
        await _api.crear('motocicletas', datos);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      _mostrarMensaje(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  void _mostrarMensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto)),
    );
  }

  String? _campoObligatorio(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Escribe este dato.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar motocicleta' : 'Registrar motocicleta'),
      ),
      body: _cargandoClientes
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formulario,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: _clienteSeleccionado,
                    decoration: const InputDecoration(
                      labelText: 'Cliente',
                      border: OutlineInputBorder(),
                    ),
                    items: _clientes.map((cliente) {
                      final id = (cliente['id_cliente'] as num).toInt();
                      return DropdownMenuItem(
                        value: id,
                        child: Text('${cliente['nombre']}'),
                      );
                    }).toList(),
                    onChanged: (id) => setState(() => _clienteSeleccionado = id),
                    validator: (id) =>
                        id == null ? 'Selecciona un cliente.' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _placa,
                    decoration: const InputDecoration(
                      labelText: 'Placa',
                      border: OutlineInputBorder(),
                    ),
                    validator: _campoObligatorio,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _marca,
                    decoration: const InputDecoration(
                      labelText: 'Marca',
                      border: OutlineInputBorder(),
                    ),
                    validator: _campoObligatorio,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _modelo,
                    decoration: const InputDecoration(
                      labelText: 'Modelo',
                      border: OutlineInputBorder(),
                    ),
                    validator: _campoObligatorio,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _anio,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Año',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _cilindraje,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Cilindraje',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _kilometraje,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Kilometraje',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 22),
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
                  if (_clientes.isEmpty) ...[
                    const SizedBox(height: 12),
                    const Text(
                      'No hay clientes disponibles. Registra un cliente desde la API.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

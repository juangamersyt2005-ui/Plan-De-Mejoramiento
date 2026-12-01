import 'dart:convert';

import 'package:http/http.dart' as http;

class ServicioApi {
  static const String direccionBase = String.fromEnvironment(
    'URL_API',
    defaultValue: 'https://api-taller-motos-flask.onrender.com/api',
  );

  ServicioApi({http.Client? cliente}) : _cliente = cliente ?? http.Client();

  final http.Client _cliente;

  Uri _crearDireccion(String ruta) {
    final base = direccionBase.endsWith('/')
        ? direccionBase.substring(0, direccionBase.length - 1)
        : direccionBase;
    return Uri.parse('$base/$ruta');
  }

  Future<dynamic> _enviar(
    String metodo,
    String ruta, [
    Map<String, dynamic>? datos,
  ]) async {
    final direccion = _crearDireccion(ruta);
    final encabezados = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    late http.Response respuesta;
    if (metodo == 'GET') {
      respuesta = await _cliente.get(direccion, headers: encabezados);
    } else if (metodo == 'POST') {
      respuesta = await _cliente.post(
        direccion,
        headers: encabezados,
        body: jsonEncode(datos),
      );
    } else if (metodo == 'PUT') {
      respuesta = await _cliente.put(
        direccion,
        headers: encabezados,
        body: jsonEncode(datos),
      );
    } else {
      respuesta = await _cliente.delete(direccion, headers: encabezados);
    }

    final contenido = respuesta.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(utf8.decode(respuesta.bodyBytes)) as Map<String, dynamic>;
    if (respuesta.statusCode < 200 || respuesta.statusCode >= 300) {
      throw Exception(
        contenido['error'] ?? 'No se pudo completar la solicitud.',
      );
    }
    return contenido;
  }

  Future<List<Map<String, dynamic>>> listar(String recurso) async {
    final respuesta = await _enviar('GET', recurso) as Map<String, dynamic>;
    final datos = respuesta['datos'] as List<dynamic>;
    return datos.map((dato) => Map<String, dynamic>.from(dato)).toList();
  }

  Future<Map<String, dynamic>> consultar(String ruta) async {
    return await _enviar('GET', ruta) as Map<String, dynamic>;
  }

  Future<void> crear(String recurso, Map<String, dynamic> datos) async {
    await _enviar('POST', recurso, datos);
  }

  Future<void> actualizar(
    String recurso,
    int id,
    Map<String, dynamic> datos,
  ) async {
    await _enviar('PUT', '$recurso/$id', datos);
  }

  Future<void> eliminar(String recurso, int id) async {
    await _enviar('DELETE', '$recurso/$id');
  }
}

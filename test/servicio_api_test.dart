import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:flutter_application_1/servicios/servicio_api.dart';

void main() {
  group('ServicioApi', () {
    test('usa Render por HTTPS como dirección predeterminada', () {
      expect(
        ServicioApi.direccionBase,
        'https://api-taller-motos-flask.onrender.com/api',
      );
    });

    test('consulta y convierte la lista de registros', () async {
      late Uri direccion;
      final api = ServicioApi(
        cliente: MockClient((solicitud) async {
          direccion = solicitud.url;
          expect(solicitud.method, 'GET');
          return http.Response(
            '{"datos":[{"id_cliente":7,"nombre":"Camila"}]}',
            200,
          );
        }),
      );

      final datos = await api.listar('clientes');

      expect(direccion.host, 'api-taller-motos-flask.onrender.com');
      expect(direccion.path, '/api/clientes');
      expect(datos, [
        {'id_cliente': 7, 'nombre': 'Camila'},
      ]);
    });

    test('crea registros con POST y JSON', () async {
      final api = ServicioApi(
        cliente: MockClient((solicitud) async {
          expect(solicitud.method, 'POST');
          expect(solicitud.url.path, '/api/clientes');
          expect(jsonDecode(solicitud.body), {
            'nombre': 'Camila',
            'documento': 'CC-700',
          });
          return http.Response('{"mensaje":"creado"}', 200);
        }),
      );

      await api.crear('clientes', {'nombre': 'Camila', 'documento': 'CC-700'});
    });

    test('actualiza registros con PUT', () async {
      final api = ServicioApi(
        cliente: MockClient((solicitud) async {
          expect(solicitud.method, 'PUT');
          expect(solicitud.url.path, '/api/servicios/4');
          expect(jsonDecode(solicitud.body), {'precio': 50000});
          return http.Response('{"mensaje":"actualizado"}', 200);
        }),
      );

      await api.actualizar('servicios', 4, {'precio': 50000});
    });

    test('elimina registros con DELETE', () async {
      final api = ServicioApi(
        cliente: MockClient((solicitud) async {
          expect(solicitud.method, 'DELETE');
          expect(solicitud.url.path, '/api/repuestos/9');
          return http.Response('{"mensaje":"eliminado"}', 200);
        }),
      );

      await api.eliminar('repuestos', 9);
    });
  });
}

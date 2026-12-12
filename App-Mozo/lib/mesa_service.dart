import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class MesaService {
  // Dirección base del backend Laravel al que se envían las solicitudes.
  static const String baseUrl = 'http://69.6.207.221';

  // Descarga las mesas y sus importes pendientes; devuelve los registros de data.
  // Falla si hay error HTTP o si la API indica que la operación no fue exitosa.
  static Future<List<Map<String, dynamic>>> obtenerMesas() async {
    final response = await http
        .get(Uri.parse('$baseUrl/api/mesas'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Error al obtener las mesas: ${response.statusCode}');
    }

    final Map<String, dynamic> respuesta =
        jsonDecode(response.body) as Map<String, dynamic>;

    debugPrint(response.body);

    if (respuesta['exito'] != true) {
      throw Exception('Laravel no devolvió las mesas correctamente.');
    }

    final List<dynamic> datos = respuesta['data'] ?? [];

    return datos.map((mesa) => Map<String, dynamic>.from(mesa as Map)).toList();
  }

  // Descarga los pedidos pendientes de una mesa usando su ID real del servidor.
  static Future<List<Map<String, dynamic>>> obtenerPedidosPendientes(
    int idMesa,
  ) async {
    final response = await http
        .get(Uri.parse('$baseUrl/api/mesas/$idMesa/pedidos-pendientes'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception(
        'Error al obtener los pedidos pendientes: ${response.statusCode}',
      );
    }

    final Map<String, dynamic> respuesta =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (respuesta['exito'] != true) {
      throw Exception('Laravel no devolvió los pedidos correctamente.');
    }

    final List<dynamic> datos = respuesta['data'] ?? [];

    return datos
        .map((pedido) => Map<String, dynamic>.from(pedido as Map))
        .toList();
  }

  // Cambia el estado de un pedido a servido (fk_id_estado = 4).
  // Verifica tanto el código HTTP como la confirmación del backend.
  static Future<void> marcarPedidoComoServido(int idPedido) async {
    final response = await http
        .patch(
          Uri.parse('$baseUrl/api/cocina/pedidos/$idPedido/estado'),
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'fk_id_estado': 4}),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception(
        'No se pudo marcar el pedido como servido: '
        '${response.statusCode}',
      );
    }

    final respuesta = jsonDecode(response.body) as Map<String, dynamic>;

    if (respuesta['fk_id_estado'] != 4) {
      throw Exception('Laravel no confirmó el estado SERVIDO.');
    }
  }

  // Descarga la lista de pedidos de cocina y convierte cada elemento a un mapa.
  static Future<List<Map<String, dynamic>>> obtenerPedidosCocina() async {
    final response = await http
        .get(Uri.parse('$baseUrl/api/cocina/pedidos'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception(
        'Error al obtener los pedidos de cocina: ${response.statusCode}',
      );
    }

    final List<dynamic> datos = jsonDecode(response.body) as List<dynamic>;

    return datos
        .map((pedido) => Map<String, dynamic>.from(pedido as Map))
        .toList();
  }

  // Descarga las secciones que la pantalla de mesas puede usar como filtros.
  static Future<List<Map<String, dynamic>>> obtenerSecciones() async {
    final response = await http
        .get(Uri.parse('$baseUrl/api/secciones'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Error al obtener las secciones: ${response.statusCode}');
    }

    final Map<String, dynamic> respuesta =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (respuesta['exito'] != true) {
      throw Exception('Laravel no devolvió las secciones correctamente.');
    }

    final List<dynamic> datos = respuesta['data'] ?? [];

    return datos
        .map((seccion) => Map<String, dynamic>.from(seccion as Map))
        .toList();
  }

  // Descarga las categorías del backend. La pantalla debe invocar este método
  // para usarlas; el servicio por sí solo no las muestra ni las crea.
  static Future<List<Map<String, dynamic>>> obtenerCategorias() async {
    final response = await http
        .get(Uri.parse('$baseUrl/api/v1/categorias'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception(
        'Error al obtener las categorías: ${response.statusCode}',
      );
    }

    final Map<String, dynamic> respuesta =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (respuesta['exito'] != true) {
      throw Exception('Laravel no devolvió las categorías correctamente.');
    }

    final List<dynamic> datos = respuesta['data'] ?? [];

    return datos
        .map((categoria) => Map<String, dynamic>.from(categoria as Map))
        .toList();
  }

 
}

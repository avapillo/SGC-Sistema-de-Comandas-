import 'dart:convert';
import 'package:http/http.dart' as http;

class ProductoService {
  // =====================================================
  // URL DE LARAVEL
  // =====================================================

  // Base común para los endpoints del catálogo de productos.
  static const String baseUrl = 'http://69.6.207.221';

  // =====================================================
  // OBTENER PRODUCTOS
  // =====================================================

  // Descarga el catálogo completo desde Laravel y devuelve la lista de data.
  // Las pantallas de categorías filtran esta lista para mostrar sus productos.
  // Lanza una excepción si falla la solicitud o la API no confirma el éxito.
  static Future<List<Map<String, dynamic>>> obtenerProductos() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/v1/productos'),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> respuesta =
          jsonDecode(response.body);

      if (respuesta['exito'] == true) {
        final List<dynamic> datos = respuesta['data'] ?? [];

        return datos
            .map(
              (producto) =>
                  Map<String, dynamic>.from(producto),
            )
            .toList();
      }

      throw Exception(
        'La API no devolvió los productos correctamente.',
      );
    }

    throw Exception(
      'Error al obtener los productos. '
      'Código: ${response.statusCode}',
    );
  }
}
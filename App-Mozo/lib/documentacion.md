# Documentación de archivos principales de App Mozo

Este documento describe `main.dart`, `mesa_service.dart`, `producto_service.dart`
y `usuario_sesion.dart`, ubicados en esta carpeta. También diferencia las
funciones propias del proyecto de las APIs que proporciona Dart, Flutter y el
paquete HTTP.

## Archivos

### `main.dart`

Es el punto de entrada de la aplicación.

- `main()` llama a `runApp(const AppMozo())` para iniciar la interfaz Flutter.
- `AppMozo` es un `StatelessWidget` definido por el proyecto.
- `AppMozo.build()` devuelve el `MaterialApp`, configura el tema y establece
  `LoginScreen` como pantalla inicial.

### `mesa_service.dart`

`MesaService` agrupa solicitudes HTTP relacionadas con mesas, secciones y
pedidos. Usa `baseUrl` como dirección base del backend Laravel.

| Método | Solicitud | Qué hace |
| --- | --- | --- |
| `obtenerMesas()` | `GET /api/mesas` | Obtiene las mesas y sus importes pendientes. Espera una respuesta con `exito: true` y una lista `data`. |
| `obtenerPedidosPendientes(idMesa)` | `GET /api/mesas/{idMesa}/pedidos-pendientes` | Obtiene los pedidos pendientes de una mesa, usando su ID del servidor. |
| `marcarPedidoComoServido(idPedido)` | `PATCH /api/cocina/pedidos/{idPedido}/estado` | Envía `fk_id_estado: 4` y valida que el servidor confirme ese estado. |
| `obtenerPedidosCocina()` | `GET /api/cocina/pedidos` | Obtiene la lista de pedidos de cocina y la convierte a mapas. |
| `obtenerSecciones()` | `GET /api/secciones` | Obtiene las secciones que pueden usarse como filtros en la pantalla de mesas. |
| `obtenerCategorias()` | `GET /api/v1/categorias` | Obtiene las categorías del backend. El método existe, aunque actualmente las pantallas no lo invocan para construir su menú de categorías. |

Las solicitudes tienen un límite de espera de 10 segundos. Cuando el código HTTP
no es exitoso o la respuesta no cumple la estructura esperada, estos métodos
lanzan una excepción. La pantalla que los invoca debe capturarla y decidir cómo
informar el error.

### `producto_service.dart`

`ProductoService` centraliza la consulta del catálogo de productos.

- `obtenerProductos()` realiza `GET /api/v1/productos`.
- Si la respuesta HTTP es exitosa y contiene `exito: true`, devuelve la lista
  `data` como mapas.
- En caso de error HTTP o de una respuesta de API no exitosa, lanza una
  excepción.

Las pantallas de categorías reciben el catálogo y lo filtran para presentar los
productos de su categoría. Esta solicitud no establece un timeout explícito.

### `usuario_sesion.dart`

`UsuarioSesion` mantiene en memoria los datos del usuario autenticado:
identificador, nombre y rol.

- `establecer(...)` copia los datos recibidos durante el inicio de sesión.
- `limpiar()` restablece los valores de sesión.
- El constructor privado `UsuarioSesion._()` evita crear instancias desde otras
  partes de la aplicación; se accede a los campos y métodos de forma estática.

Los valores no se guardan en disco, por lo que esta clase no proporciona
persistencia después de cerrar o reiniciar la aplicación.

## Flujo general

1. Flutter ejecuta `main()` y `runApp()` monta `AppMozo`.
2. `AppMozo` muestra `LoginScreen`.
3. La pantalla de inicio de sesión valida las credenciales y consulta el backend.
   Si el acceso es exitoso, llama a `UsuarioSesion.establecer(...)` y navega al
   menú.
4. El menú solicita las mesas y secciones mediante `MesaService`; con esos datos
   presenta las mesas y sus filtros.
5. Al abrir el detalle de una mesa, la pantalla solicita sus pedidos pendientes.
   Al marcar uno como servido, envía el cambio mediante `MesaService`.
6. Las pantallas de categorías llaman a `ProductoService.obtenerProductos()` y
   filtran los productos recibidos. El envío del pedido se realiza desde la
   pantalla de confirmación.

## Métodos propios y APIs del lenguaje o framework

Los métodos descritos arriba (`obtenerMesas`, `obtenerProductos`, `establecer`,
entre otros) fueron escritos para este proyecto. No vienen creados
automáticamente por el lenguaje.

| Elemento | Procedencia | Uso |
| --- | --- | --- |
| `main()` | Función definida por el proyecto; punto de entrada reconocido por Dart | Inicia la aplicación. |
| `Future`, `async`, `await`, `static`, `const` | Dart | Representan trabajo asíncrono y declaran miembros o valores. |
| `Uri.parse`, `Map`, `List`, `map()`, `toList()` | Bibliotecas y tipos básicos de Dart | Construyen direcciones y transforman los datos recibidos. |
| `jsonDecode` | Biblioteca estándar `dart:convert` | Convierte texto JSON en objetos Dart. |
| `runApp`, `StatelessWidget`, `MaterialApp`, `ThemeData`, `BuildContext` | Flutter | Inician y construyen la interfaz. |
| `http.get`, `http.patch` | Paquete `http` | Realizan las solicitudes al backend. |
| `timeout()` | API de `Future` de Dart | Limita cuánto espera una solicitud antes de fallar. |

`AppMozo`, `MesaService`, `ProductoService` y `UsuarioSesion` son clases del
proyecto. En cambio, `StatelessWidget` y `MaterialApp` pertenecen a Flutter; por
eso `AppMozo` hereda de la primera y su método `build()` implementa el contrato
de construcción de widgets.
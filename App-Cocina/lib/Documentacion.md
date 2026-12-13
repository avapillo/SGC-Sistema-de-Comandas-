# App Cocina: métodos, lógica y framework

Este documento describe los métodos y el flujo de `main.dart` y
`login_screen.dart`, que contienen la aplicación Flutter de cocina.

## Archivos y responsabilidades

### `main.dart`

#### Inicio y configuración

- `main()` es la función de entrada del programa. Está escrita en el proyecto
  y Flutter la ejecuta para iniciar la app mediante `runApp`.
- `ProyecMozo.build()` crea el `MaterialApp`, configura el tema y muestra
  `LoginScreen`.
- `servidorLaravel` guarda la URL base que se pasa al login y que usa la
  pantalla de cocina para consultar el backend.

#### Modelos de datos

- `Producto` representa cada elemento de un pedido: cantidad, nombre, detalle,
  observación e imagen. Su constructor recibe esos valores.
- `Pedido` representa un pedido de cocina: número, mesa, hora y productos.
  También conserva los estados locales `preparando` y `guardandoEstado`.

#### Lógica de pedidos

Estos métodos están en `_PedidosCocinaScreenState`:

| Método | Función |
| --- | --- |
| `initState()` | Ejecuta `cargarPedidos()` al abrir la pantalla. |
| `cargarPedidos()` | Hace `GET /api/cocina/pedidos`, comprueba la respuesta, interpreta sus datos y arma objetos `Pedido` y `Producto`. Omite pedidos ya listos y actualiza la lista, la carga o el error. |
| `_estaPreparando(estado)` | Normaliza el texto del estado y determina si corresponde a “preparando”. |
| `_formatearHora(valor)` | Convierte una hora o fecha recibida a `HH:mm`; si no puede interpretarla, conserva el texto recibido. |
| `actualizarEstadoPedido(pedido, nuevoEstado)` | Envía un `PATCH` a Laravel. Si tiene éxito, cambia el estado local; al pasar a listo, quita el pedido de pendientes y lo agrega a `pedidosAnteriores`. Informa el resultado con un mensaje. |
| `comenzarPreparacion(pedido)` | Llama a `actualizarEstadoPedido` con el estado `2` (preparando). |
| `pedidoListo(pedido)` | Llama a `actualizarEstadoPedido` con el estado `3` (listo). |
| `mostrarPedidosAnteriores()` | Abre un diálogo con los pedidos que se marcaron como listos durante esta ejecución. |

#### Interfaz de cocina

- `_PedidosCocinaScreenState.build()` construye la pantalla principal: barra,
  botones de actualizar e historial, mensajes de error y lista o grilla de
  pedidos.
- `_pantallaVacia()` presenta el indicador de carga, un mensaje de error o el
  estado sin pedidos.
- `_TarjetaPedido.build()` presenta una tarjeta y acomoda su contenido según el
  ancho disponible.
- `_TarjetaPedido._encabezado()` muestra número, mesa, hora y estado.
- `_TarjetaPedido._botones()` muestra “PREPARAR” o “PEDIDO LISTO” y conecta el
  botón con el callback correspondiente.
- `_ProductoPedido.build()` muestra la cantidad, nombre, ingredientes,
  observaciones e imagen de cada producto.
- `_ImagenProducto.build()` decide entre mostrar una imagen o un marcador vacío.
- `_ImagenProducto._imagenVacia()` construye ese marcador.
- `_ImagenConAlternativasState.build()` intenta cargar la URL de imagen actual.
  Si falla, avanza a la siguiente URL disponible; cuando ya no quedan, presenta
  el icono de imagen no disponible.

#### Lógica auxiliar de imágenes

- `_ImagenProducto._posiblesUrls()` normaliza la ruta recibida y prepara dos
  direcciones alternativas para buscar la imagen en Laravel.
- `_ImagenConAlternativas.createState()` crea el estado que conserva el índice
  de la URL que se está intentando.

### `login_screen.dart`

- El constructor de `LoginScreen` recibe `apiBaseUrl` y `destino`. Así el login
  no fija la dirección ni la pantalla siguiente por su cuenta.
- `createState()` crea `_LoginScreenState`, que conserva el contenido de los
  campos y el estado de carga.
- `dispose()` libera los dos `TextEditingController` al cerrar la pantalla.
- `iniciarSesion()` valida que email y contraseña no estén vacíos, envía
  `POST /api/login-app` con las credenciales y lee la respuesta JSON. Si el
  servidor responde con código `200` y `exito: true`, reemplaza la pantalla por
  `destino`. En caso de rechazo o de error de conexión, muestra un `SnackBar`.
  El código incluye un ejemplo comentado de control por rol, pero actualmente
  no restringe el acceso por rol.
- `build()` crea el formulario, el logo, los campos y el botón; también adapta
  el diseño al ancho disponible y refleja el estado de carga.
- `campo()` construye un campo de texto reutilizable para email o contraseña.
  Configura el icono, la ocultación del texto y el estilo del campo.

## Flujo general de ejecución

1. Flutter invoca `main()` y `runApp()` monta `ProyecMozo`.
2. `ProyecMozo.build()` configura la app y crea `LoginScreen`, pasándole la URL
   de Laravel y una función que construye `PedidosCocinaScreen` como destino.
3. El usuario escribe sus credenciales. `iniciarSesion()` valida los campos y
   envía la solicitud al endpoint de login.
4. Si el servidor acepta las credenciales, `Navigator.pushReplacement()` abre
   la pantalla de cocina. Si no, el login informa el error y permanece visible.
5. `PedidosCocinaScreen.initState()` llama a `cargarPedidos()`. La respuesta se
   transforma en modelos y se muestra en la interfaz.
6. Al tocar “PREPARAR” o “PEDIDO LISTO”, el callback llama a
   `comenzarPreparacion()` o `pedidoListo()`. Ambos actualizan el estado en
   Laravel mediante `actualizarEstadoPedido()` y refrescan la interfaz.

## APIs predefinidas y métodos del proyecto

Los nombres de los métodos propios se definen en estos archivos. No son
generados automáticamente por Dart o Flutter. Algunos implementan métodos que
el framework espera que la app sobrescriba.

| Elemento | Procedencia | Uso en la app |
| --- | --- | --- |
| `main()` | Función definida por el proyecto; nombre convencional de entrada de Dart | Inicia la app. |
| `runApp()` | Flutter | Monta el widget raíz. |
| `StatelessWidget`, `StatefulWidget`, `State`, `Widget`, `BuildContext` | Flutter | Tipos base para crear pantallas y widgets. |
| `createState()` | Método implementado por la app para el contrato de `StatefulWidget` | Crea el objeto de estado de una pantalla. |
| `build()` | Método implementado por la app para el contrato de widgets Flutter | Describe qué interfaz debe renderizarse. |
| `initState()`, `dispose()` | Ciclo de vida de `State` en Flutter | Inicializan recursos al abrir una pantalla y los liberan al cerrarla. |
| `setState()` y `mounted` | `State` de Flutter | Actualiza la interfaz y permite comprobar que la pantalla siga activa. |
| `Navigator`, `MaterialPageRoute`, `ScaffoldMessenger`, `SnackBar` | Flutter | Navegación entre pantallas y mensajes al usuario. |
| `TextEditingController`, `MediaQuery`, `Scaffold`, `TextField`, `Image`, `ListView` | Flutter | Control de campos, consulta de tamaño y construcción de la interfaz. |
| `showDialog()`, `Image.network()`, `WidgetsBinding.addPostFrameCallback()` | Flutter | Diálogos, carga de imágenes de red y ejecución de una acción después de renderizar un frame. |
| `http.get()`, `http.post()`, `http.patch()` | Paquete `http` | Solicitudes al backend; no son métodos propios de Dart. |
| `timeout()` | `Future` de Dart | Limita el tiempo de espera de solicitudes de red. |
| `Future`, `async`, `await`, `try`, `catch`, `finally` | Dart | Ejecución asíncrona y manejo de errores. |
| `jsonDecode()` y `jsonEncode()` | Biblioteca estándar `dart:convert` | Conversión entre texto JSON y objetos Dart. |
| `Uri.parse()`, `DateTime.tryParse()`, `RegExp` | Bibliotecas estándar de Dart | Interpretación de URL, fechas y formatos de hora. |
| `int.tryParse()`, `RegExp.firstMatch()` | Bibliotecas estándar de Dart | Conversión segura a entero y búsqueda del formato de hora. |
| `trim()`, `toLowerCase()`, `replaceFirst()`, `replaceAll()`, `padLeft()` | Métodos de `String` de Dart | Limpieza, normalización y formato de los valores recibidos. |
| `where()`, `map()`, `toList()`, `add()`, `remove()`, `removeWhere()`, `insert()` | Métodos de colecciones de Dart | Filtrado, conversión y actualización de las listas de pedidos. |

En particular, `build()` no trae el diseño ya implementado: es un método
sobrescrito por el proyecto para describir la interfaz. Del mismo modo,
`initState()` y `dispose()` son puntos del ciclo de vida de Flutter, mientras
que el contenido de esos métodos lo define la aplicación.
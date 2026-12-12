// Conserva los datos del usuario autenticado mientras la app está en ejecución.
// Estos campos estáticos no se guardan en disco ni persisten al cerrar la app.
class UsuarioSesion {
  UsuarioSesion._();

  // Valores iniciales antes de establecer una sesión válida.
  static int id = 0;
  static String nombre = 'Admin';
  static String rol = 'Administrador';

  // Copia a la sesión los datos obtenidos durante el inicio de sesión.
  static void establecer({
    required int idUsuario,
    required String nombreUsuario,
    required String rolUsuario,
  }) {
    id = idUsuario;
    nombre = nombreUsuario;
    rol = rolUsuario;
  }

  // Restablece los datos cuando se cierra la sesión.
  static void limpiar() {
    id = 0;
    nombre = '';
    rol = '';
  }
}
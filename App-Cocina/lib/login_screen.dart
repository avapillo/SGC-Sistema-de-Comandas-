
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class LoginScreen extends StatefulWidget {
  final String apiBaseUrl;
  final WidgetBuilder destino;

  // Recibe la URL del backend y la pantalla que se abre tras autenticar.
  const LoginScreen({
    super.key,
    required this.apiBaseUrl,
    required this.destino,
  });

  // Crea el estado que contiene la lógica y los datos del formulario.
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

// ==================== LÓGICA DEL LOGIN ====================
class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool ocultarPassword = true;
  bool cargando = false;

  static const Color azulOscuro = Color(0xFF121A2B);
  static const Color azul = Color.fromARGB(255, 22, 58, 82);
  static const Color crema = Color(0xFFF8F6F0);

  // Libera los controladores de texto al retirar la pantalla.
  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // Valida las credenciales, consulta Laravel y navega si el acceso es válido.
  Future<void> iniciarSesion() async {
    // trim() y isEmpty comprueban que ambos campos tengan contenido.
    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      // ScaffoldMessenger y SnackBar muestran el error dentro de la interfaz.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Completá el email y la contraseña'),
        ),
      );
      return;
    }

    // setState actualiza cargando para deshabilitar el botón y mostrar progreso.
    setState(() {
      cargando = true;
    });

    try {
      // http.post envía las credenciales al endpoint de autenticación.
      final respuesta = await http.post(
        // Uri.parse construye la dirección; jsonEncode serializa el cuerpo JSON.
        Uri.parse('${widget.apiBaseUrl}/api/login-app'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'gmail': emailController.text.trim(),
          'contrasenia': passwordController.text,
        }),
      );

      // jsonDecode convierte la respuesta JSON a objetos Dart.
      final datos = jsonDecode(respuesta.body);

      // mounted evita usar el contexto si la pantalla ya fue cerrada.
      if (!mounted) return;

      if (respuesta.statusCode == 200 && datos['exito'] == true) {

        // -------------------------------------------------
        // CONTROL OPCIONAL POR ROL:
        // Actualmente NO se restringe el acceso por rol.
        //
        // Si el profesor solicita que solamente determinados
        // usuarios puedan entrar a cocina, el control se
        // incorporaría aquí, antes de abrir la pantalla.
        //
        // Ejemplo orientativo:
        // final roles = datos['usuario']['roles'] as List;
        // final rol = roles.first.toString();
        //
        // if (rol != 'ROL_PERMITIDO') {
        //   ScaffoldMessenger.of(context).showSnackBar(
        //     const SnackBar(
        //       content: Text('No tenés permiso para ingresar.'),
        //     ),
        //   );
        //   return;
        // }
        // -------------------------------------------------

        // Navigator reemplaza el login con la pantalla destino recibida.
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: widget.destino,
          ),
        );
      } else {
        // Si el servidor rechaza el acceso, muestra el mensaje de la respuesta.
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              datos['mensaje'] ?? 'No se pudo iniciar sesión.',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      // Informa fallas de conexión o errores durante la solicitud.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo conectar con el servidor. Verificá que Laravel esté funcionando.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        // Restablece el estado de carga tanto si hubo éxito como si hubo error.
        setState(() {
          cargando = false;
        });
      }
    }
  }

  // ==================== INICIO DE LA INTERFAZ ====================
  // build organiza el logo, formulario, campos y botón de ingreso.
  @override
  Widget build(BuildContext context) {
    final anchoPantalla = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: azulOscuro,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 25,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 360,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // LOGO
                  Image.asset(
                    'assets/eee.jpeg',
                    width: 165,
                    height: 145,
                    fit: BoxFit.contain,
                  ),

                  const SizedBox(height: 25),

                  // TARJETA DEL LOGIN
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 26,
                      vertical: 27,
                    ),
                    decoration: BoxDecoration(
                      color: crema,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                    color: Colors.black.withValues(alpha: 0.20),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // TITULO
                        Center(
                          child: Text(
                            'RestoGest - Área de Cocina',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: azulOscuro,
                              fontSize: anchoPantalla < 380 ? 17 : 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        const SizedBox(height: 7),

                        const Center(
                          child: Text(
                            'Ingresa tus credenciales para acceder',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ),

                        const SizedBox(height: 23),

                        // EMAIL
                        const Text(
                          'Email',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: azulOscuro,
                          ),
                        ),

                        const SizedBox(height: 6),

                        // campo() construye el control visual para el email.
                        campo(
                          controller: emailController,
                          hint: 'ej: cocina@email.com',
                          ocultar: false,
                        ),

                        const SizedBox(height: 17),

                        // CONTRASEÑA
                        const Text(
                          'Contraseña',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: azulOscuro,
                          ),
                        ),

                        const SizedBox(height: 6),

                        // campo() configura la contraseña como texto oculto.
                        campo(
                          controller: passwordController,
                          hint: '',
                          ocultar: ocultarPassword,
                          sufijo: IconButton(
                            onPressed: () {
                              // setState alterna la visibilidad y actualiza el icono.
                              setState(() {
                                ocultarPassword = !ocultarPassword;
                              });
                            },
                            icon: Icon(
                              ocultarPassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              size: 19,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),

                        const SizedBox(height: 23),

                        // BOTON INICIAR SESION
                        SizedBox(
                          height: 41,
                          width: double.infinity,
                          child: ElevatedButton(
                            // El botón llama a iniciarSesion cuando no está cargando.
                            onPressed: cargando ? null : iniciarSesion,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: azul,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: azul,
                              elevation: 1,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: cargando
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Iniciar Sesión',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Icon(
                                        Icons.arrow_forward,
                                        size: 17,
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Construye un TextField reutilizable con estilo, icono y ocultación opcional.
  Widget campo({
    required TextEditingController controller,
    required String hint,
    required bool ocultar,
    Widget? sufijo,
  }) {
    final esEmail = controller == emailController;

    return SizedBox(
      height: 46,
      child: TextField(
        controller: controller,
        obscureText: ocultar,
        style: const TextStyle(
          fontSize: 13,
          color: Colors.black87,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            fontSize: 12,
            color: Colors.black45,
          ),
          prefixIcon: Icon(
            esEmail ? Icons.email_outlined : Icons.lock_outline,
            size: 17,
            color: Colors.grey.shade600,
          ),
          suffixIcon: sufijo,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(
              color: Color(0xFFE2E8F0),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(
              color: Color(0xFFD9D9D9),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(
              color: azul,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}

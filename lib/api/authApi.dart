import 'package:dio/dio.dart';
import 'config.dart';

class AuthApi {
  final Dio _dio = ApiConfig.dio;

  /// Inicia sesión con correo y contraseña
  ///
  /// Parámetros:
  /// - [correo]: Email del usuario
  /// - [password]: Contraseña del usuario
  ///
  /// Retorna un [Response] con la estructura:
  /// ```json
  /// {
  ///   "ok": true,
  ///   "usuario": {
  ///     "id": 2,
  ///     "correo": "luis@gmail.com",
  ///     "token": "eyJhbGc...",
  ///     "rol": "cliente",
  ///     "cliente": {...}
  ///   }
  /// }
  /// ```
  Future<Response> login(String correo, String password) async {
    try {
      final response = await _dio.post(
        '/users/auth',
        data: {'correo': correo, 'password': password},
      );

      return response;
    } on DioException catch (e) {
      // Manejo de errores específicos
      if (e.response != null) {
        // El servidor respondió con un código de error
        throw Exception('Error en login: ${e.response?.data}');
      } else {
        // Error de conexión o timeout
        throw Exception('Error de conexión: ${e.message}');
      }
    }
  }

  /// Extrae y guarda el token de la respuesta del login
  void saveToken(Response response) {
    if (response.data['ok'] == true) {
      final token = response.data['usuario']['token'];
      if (token != null) {
        ApiConfig.setAuthToken(token);
      }
    }
  }

  /// Cierra sesión y elimina el token
  void logout() {
    ApiConfig.removeAuthToken();
  }
}

// Modelo para mapear la respuesta del login
class LoginResponse {
  final bool ok;
  final UsuarioResponse usuario;

  LoginResponse({required this.ok, required this.usuario});

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      ok: json['ok'] ?? false,
      usuario: UsuarioResponse.fromJson(json['usuario']),
    );
  }

  Map<String, dynamic> toJson() {
    return {'ok': ok, 'usuario': usuario.toJson()};
  }
}

class UsuarioResponse {
  final int id;
  final String correo;
  final String token;
  final String rol;
  final ClienteData? cliente;

  UsuarioResponse({
    required this.id,
    required this.correo,
    required this.token,
    required this.rol,
    this.cliente,
  });

  factory UsuarioResponse.fromJson(Map<String, dynamic> json) {
    return UsuarioResponse(
      id: json['id'],
      correo: json['correo'],
      token: json['token'],
      rol: json['rol'],
      cliente: json['cliente'] != null
          ? ClienteData.fromJson(json['cliente'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'correo': correo,
      'token': token,
      'rol': rol,
      'cliente': cliente?.toJson(),
    };
  }
}

class ClienteData {
  final int id;
  final int usuarioId;
  final String nombres;
  final String apellidoMaterno;
  final String apellidoPaterno;
  final String ci;
  final String telefono;

  ClienteData({
    required this.id,
    required this.usuarioId,
    required this.nombres,
    required this.apellidoMaterno,
    required this.apellidoPaterno,
    required this.ci,
    required this.telefono,
  });

  factory ClienteData.fromJson(Map<String, dynamic> json) {
    return ClienteData(
      id: json['id'],
      usuarioId: json['usuario_id'],
      nombres: json['nombres'],
      apellidoMaterno: json['apellidoMaterno'],
      apellidoPaterno: json['apellidoPaterno'],
      ci: json['ci'],
      telefono: json['telefono'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'usuario_id': usuarioId,
      'nombres': nombres,
      'apellidoMaterno': apellidoMaterno,
      'apellidoPaterno': apellidoPaterno,
      'ci': ci,
      'telefono': telefono,
    };
  }
}

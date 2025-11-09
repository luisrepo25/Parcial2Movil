import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'config.dart';

class NotificationApi {
  final Dio _dio = ApiConfig.dio;

  /// Registra el token FCM del dispositivo del usuario
  ///
  /// Parámetros:
  /// - [fcmToken]: Token FCM del dispositivo
  ///
  /// Retorna un [RegisterTokenResponse] con la estructura:
  /// ```json
  /// {
  ///   "ok": true,
  ///   "message": "Token FCM registrado exitosamente"
  /// }
  /// ```
  Future<RegisterTokenResponse> registerToken() async {
    try {
      //Obtener el fcmtoken del shared preferences
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      String? fcmToken = prefs.getString('fcm_token');

      final response = await _dio.post(
        '/notifications/register-token/',
        data: {'token': fcmToken},
      );
      return RegisterTokenResponse.fromJson(response.data);
    } on DioException catch (e) {
      // Manejo de errores específicos
      if (e.response != null) {
        // El servidor respondió con un código de error
        throw Exception(
          'Error al registrar token: ${e.response?.data['message'] ?? e.response?.data}',
        );
      } else {
        // Error de conexión o timeout
        throw Exception('Error de conexión: ${e.message}');
      }
    }
  }

  /// Obtiene todas las notificaciones del usuario autenticado
  ///
  /// Requiere token JWT en los headers (se agrega automáticamente por ApiConfig)
  ///
  /// Retorna un [NotificationsResponse] con la estructura:
  /// ```json
  /// {
  ///   "ok": true,
  ///   "notificaciones": [...],
  ///   "total": 2
  /// }
  /// ```
  Future<NotificationsResponse> getMyNotifications() async {
    try {
      final response = await _dio.get('/notifications/my-notifications/');
      return NotificationsResponse.fromJson(response.data);
    } on DioException catch (e) {
      // Manejo de errores específicos
      if (e.response != null) {
        throw Exception(
          'Error al obtener notificaciones: ${e.response?.data['message'] ?? e.response?.data}',
        );
      } else {
        throw Exception('Error de conexión: ${e.message}');
      }
    }
  }

  /// Marca una notificación como leída
  ///
  /// Parámetros:
  /// - [notificacionId]: ID de la notificación a marcar como leída
  ///
  /// Requiere token JWT en los headers (se agrega automáticamente por ApiConfig)
  ///
  /// Retorna un [Response] indicando el resultado
  Future<Response> markAsRead(int notificacionId) async {
    try {
      final response = await _dio.put('/notifications/read/$notificacionId/');
      return response;
    } on DioException catch (e) {
      // Manejo de errores específicos
      if (e.response != null) {
        throw Exception(
          'Error al marcar como leída: ${e.response?.data['message'] ?? e.response?.data}',
        );
      } else {
        throw Exception('Error de conexión: ${e.message}');
      }
    }
  }
}

// Modelo para mapear la respuesta del registro de token
class RegisterTokenResponse {
  final bool ok;
  final String message;

  RegisterTokenResponse({required this.ok, required this.message});

  factory RegisterTokenResponse.fromJson(Map<String, dynamic> json) {
    return RegisterTokenResponse(
      ok: json['ok'] ?? false,
      message: json['message'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'ok': ok, 'message': message};
  }
}

// Modelo para mapear la respuesta de obtener notificaciones
class NotificationsResponse {
  final bool ok;
  final List<NotificationData> notificaciones;
  final int total;

  NotificationsResponse({
    required this.ok,
    required this.notificaciones,
    required this.total,
  });

  factory NotificationsResponse.fromJson(Map<String, dynamic> json) {
    return NotificationsResponse(
      ok: json['ok'] ?? false,
      notificaciones:
          (json['notificaciones'] as List<dynamic>?)
              ?.map((item) => NotificationData.fromJson(item))
              .toList() ??
          [],
      total: json['total'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ok': ok,
      'notificaciones': notificaciones.map((n) => n.toJson()).toList(),
      'total': total,
    };
  }
}

// Modelo para una notificación individual
class NotificationData {
  final int id;
  final String titulo;
  final String mensaje;
  final bool leida;
  final String createdAt;

  NotificationData({
    required this.id,
    required this.titulo,
    required this.mensaje,
    required this.leida,
    required this.createdAt,
  });

  factory NotificationData.fromJson(Map<String, dynamic> json) {
    return NotificationData(
      id: json['id'],
      titulo: json['titulo'],
      mensaje: json['mensaje'],
      leida: json['leida'] ?? false,
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titulo': titulo,
      'mensaje': mensaje,
      'leida': leida,
      'created_at': createdAt,
    };
  }

  // Método helper para obtener DateTime
  DateTime get createdAtDate => DateTime.parse(createdAt);
}

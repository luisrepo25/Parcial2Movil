import 'package:dio/dio.dart';

class ApiConfig {
  static const String baseUrl = 'https://parcial2backend.onrender.com';

  // Timeouts en milisegundos
  static const int connectTimeout = 30000; // 30 segundos
  static const int receiveTimeout = 30000; // 30 segundos

  // Instancia singleton de Dio
  static Dio? _dio;

  static Dio get dio {
    _dio ??= _createDio();
    return _dio!;
  }

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: Duration(milliseconds: connectTimeout),
        receiveTimeout: Duration(milliseconds: receiveTimeout),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Interceptor para logging en desarrollo
    dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        error: true,
        requestHeader: true,
        responseHeader: false,
        logPrint: (obj) {
          // Solo imprime en modo debug
          print(obj);
        },
      ),
    );

    // Interceptor para manejo de autenticación y errores
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Aquí puedes agregar el token de autenticación desde SharedPreferences
          // final token = await _getToken();
          // if (token != null) {
          //   options.headers['Authorization'] = 'Bearer $token';
          // }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          // Manejo de respuestas exitosas
          return handler.next(response);
        },
        onError: (error, handler) async {
          // Manejo de errores global
          if (error.response?.statusCode == 401) {
            // Token expirado o no autorizado
            // Aquí puedes redirigir al login
            print('Error 401: No autorizado');
          } else if (error.response?.statusCode == 404) {
            print('Error 404: Recurso no encontrado');
          } else if (error.response?.statusCode == 500) {
            print('Error 500: Error del servidor');
          }
          return handler.next(error);
        },
      ),
    );

    return dio;
  }

  // Método para actualizar el token de autenticación
  static void setAuthToken(String token) {
    dio.options.headers['Authorization'] = 'Bearer $token';
  }

  // Método para remover el token de autenticación
  static void removeAuthToken() {
    dio.options.headers.remove('Authorization');
  }

  // Método para cambiar la URL base si es necesario
  static void setBaseUrl(String url) {
    dio.options.baseUrl = url;
  }
}

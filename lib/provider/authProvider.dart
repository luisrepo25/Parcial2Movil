import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:smartsales_app/api/notificationApi.dart';
import '../api/authApi.dart';

enum AuthStatus { notAuthenticated, authenticating, authenticated, error }

class AuthProvider extends ChangeNotifier {
  final AuthApi _authApi = AuthApi();
  final NotificationApi _notificationApi = NotificationApi();

  AuthStatus _status = AuthStatus.notAuthenticated;
  LoginResponse? _loginResponse;
  String? _errorMessage;

  // Getters
  AuthStatus get status => _status;
  LoginResponse? get loginResponse => _loginResponse;
  UsuarioResponse? get usuario => _loginResponse?.usuario;
  ClienteData? get cliente => _loginResponse?.usuario.cliente;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading => _status == AuthStatus.authenticating;

  /// Inicia sesión con correo y contraseña
  Future<bool> login(String correo, String password) async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();

    try {
      // Llamar al API
      final response = await _authApi.login(correo, password);

      // Mapear la respuesta
      _loginResponse = LoginResponse.fromJson(response.data);

      if (_loginResponse!.ok) {
        // Guardar el token en Dio
        _authApi.saveToken(response);

        //enviar el fcm token al backend
        _notificationApi.registerToken();

        // Actualizar estado
        _status = AuthStatus.authenticated;
        _errorMessage = null;
        notifyListeners();
        return true;
      } else {
        _status = AuthStatus.error;
        _errorMessage = 'Error en la autenticación';
        notifyListeners();
        return false;
      }
    } on DioException catch (e) {
      _status = AuthStatus.error;

      if (e.response != null) {
        // Error del servidor
        final data = e.response?.data;
        if (data is Map && data.containsKey('message')) {
          _errorMessage = data['message'];
        } else if (data is Map && data.containsKey('error')) {
          _errorMessage = data['error'];
        } else {
          _errorMessage = 'Error: ${e.response?.statusCode}';
        }
      } else {
        // Error de conexión
        _errorMessage = 'Error de conexión. Verifica tu internet.';
      }

      notifyListeners();
      return false;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = 'Error inesperado: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Cierra la sesión del usuario
  void logout() {
    _authApi.logout();
    _status = AuthStatus.notAuthenticated;
    _loginResponse = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Limpia el mensaje de error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Verifica si hay una sesión activa (puedes implementar persistencia aquí)
  Future<void> checkAuthStatus() async {
    // TODO: Implementar verificación de token guardado en SharedPreferences
    // Por ejemplo:
    // final prefs = await SharedPreferences.getInstance();
    // final token = prefs.getString('token');
    // if (token != null) {
    //   ApiConfig.setAuthToken(token);
    //   _status = AuthStatus.authenticated;
    //   // Cargar datos del usuario guardados
    // }
    notifyListeners();
  }

  /// Obtiene el rol del usuario actual
  String? getUserRole() {
    return _loginResponse?.usuario.rol;
  }

  /// Verifica si el usuario es cliente
  bool isCliente() {
    return getUserRole() == 'cliente';
  }

  /// Verifica si el usuario es admin
  bool isAdmin() {
    return getUserRole() == 'admin';
  }
}

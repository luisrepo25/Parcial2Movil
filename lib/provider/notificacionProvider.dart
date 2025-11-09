import 'package:flutter/material.dart';
import '../api/notificationApi.dart';

enum NotificationStatus { initial, loading, loaded, error }

class NotificacionProvider extends ChangeNotifier {
  final NotificationApi _notificationApi = NotificationApi();

  // Estado
  NotificationStatus _status = NotificationStatus.initial;
  List<NotificationData> _notificaciones = [];
  int _total = 0;
  String _errorMessage = '';

  // Getters
  NotificationStatus get status => _status;
  List<NotificationData> get notificaciones => _notificaciones;
  int get total => _total;
  String get errorMessage => _errorMessage;

  bool get isLoading => _status == NotificationStatus.loading;
  bool get hasError => _status == NotificationStatus.error;
  bool get hasNotifications => _notificaciones.isNotEmpty;

  // Contador de notificaciones no leídas
  int get unreadCount => _notificaciones.where((notif) => !notif.leida).length;

  /// Carga todas las notificaciones del usuario
  Future<void> loadNotifications() async {
    _status = NotificationStatus.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      final response = await _notificationApi.getMyNotifications();

      _notificaciones = response.notificaciones;
      _total = response.total;
      _status = NotificationStatus.loaded;
      _errorMessage = '';
    } catch (e) {
      _status = NotificationStatus.error;
      _errorMessage = e.toString();
      _notificaciones = [];
      _total = 0;
    }

    notifyListeners();
  }

  /// Marca una notificación como leída
  ///
  /// Actualiza el estado local inmediatamente y luego sincroniza con el servidor
  Future<void> markAsRead(int notificacionId) async {
    try {
      // Actualizar el estado local primero (optimistic update)
      final index = _notificaciones.indexWhere(
        (notif) => notif.id == notificacionId,
      );

      if (index != -1) {
        // Crear una nueva notificación con leida = true
        final updatedNotification = NotificationData(
          id: _notificaciones[index].id,
          titulo: _notificaciones[index].titulo,
          mensaje: _notificaciones[index].mensaje,
          leida: true,
          createdAt: _notificaciones[index].createdAt,
        );

        _notificaciones[index] = updatedNotification;
        notifyListeners();
      }

      // Sincronizar con el servidor
      await _notificationApi.markAsRead(notificacionId);
    } catch (e) {
      // Si falla, recargar las notificaciones para obtener el estado correcto
      await loadNotifications();
      rethrow;
    }
  }

  /// Marca todas las notificaciones como leídas localmente
  ///
  /// Nota: Esto solo actualiza el estado local.
  /// Si tu backend tiene un endpoint para marcar todas como leídas,
  /// puedes agregarlo aquí.
  Future<void> markAllAsRead() async {
    try {
      // Obtener IDs de notificaciones no leídas
      final unreadIds = _notificaciones
          .where((notif) => !notif.leida)
          .map((notif) => notif.id)
          .toList();

      // Marcar cada una como leída
      for (var id in unreadIds) {
        await _notificationApi.markAsRead(id);
      }

      // Actualizar el estado local
      _notificaciones = _notificaciones.map((notif) {
        return NotificationData(
          id: notif.id,
          titulo: notif.titulo,
          mensaje: notif.mensaje,
          leida: true,
          createdAt: notif.createdAt,
        );
      }).toList();

      notifyListeners();
    } catch (e) {
      // Si falla, recargar las notificaciones
      await loadNotifications();
      rethrow;
    }
  }

  /// Obtiene una notificación específica por ID
  NotificationData? getNotificationById(int id) {
    try {
      return _notificaciones.firstWhere((notif) => notif.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Filtra notificaciones por estado de lectura
  List<NotificationData> getNotificationsByReadStatus(bool isRead) {
    return _notificaciones.where((notif) => notif.leida == isRead).toList();
  }

  /// Limpia el estado (útil para logout)
  void clear() {
    _status = NotificationStatus.initial;
    _notificaciones = [];
    _total = 0;
    _errorMessage = '';
    notifyListeners();
  }

  /// Refresca las notificaciones (pull-to-refresh)
  Future<void> refresh() async {
    await loadNotifications();
  }
}

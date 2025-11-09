import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../model/Carrito.dart';
import '../model/Producto.dart';

class CarritoProvider extends ChangeNotifier {
  final Carrito _carrito = Carrito();

  // Getters
  List<ItemCarrito> get items => _carrito.items;
  int get itemCount => _carrito.items.length;
  int get totalProductos =>
      _carrito.items.fold(0, (sum, item) => sum + item.cantidad);
  double get total => _carrito.calcularTotal();
  bool get isEmpty => _carrito.items.isEmpty;
  bool get isNotEmpty => _carrito.items.isNotEmpty;

  // Constructor - cargar carrito guardado
  CarritoProvider() {
    _loadCarrito();
  }

  /// Agrega un producto al carrito
  ///
  /// Si el producto ya existe, incrementa la cantidad
  void agregarProducto(Producto producto, {int cantidad = 1}) {
    // Verificar si el producto ya existe en el carrito
    final index = _carrito.items.indexWhere(
      (item) => item.id == producto.id.toString(),
    );

    if (index != -1) {
      // Si existe, actualizar cantidad
      final itemExistente = _carrito.items[index];
      _carrito.items[index] = ItemCarrito(
        id: itemExistente.id,
        nombre: itemExistente.nombre,
        precio: itemExistente.precio,
        cantidad: itemExistente.cantidad + cantidad,
        imagenUrl: itemExistente.imagenUrl,
        productoId: itemExistente.productoId,
      );
    } else {
      // Si no existe, agregar nuevo item
      final nuevoItem = ItemCarrito(
        id: producto.id.toString(),
        nombre: producto.nombre,
        precio: producto.precio,
        cantidad: cantidad,
        imagenUrl: producto.imagen_url,
        productoId: producto.id,
      );
      _carrito.agregarItem(nuevoItem);
    }

    _saveCarrito();
    notifyListeners();
  }

  /// Incrementa la cantidad de un item del carrito
  void incrementarCantidad(String itemId) {
    final index = _carrito.items.indexWhere((item) => item.id == itemId);

    if (index != -1) {
      final item = _carrito.items[index];
      _carrito.items[index] = ItemCarrito(
        id: item.id,
        nombre: item.nombre,
        precio: item.precio,
        cantidad: item.cantidad + 1,
        imagenUrl: item.imagenUrl,
        productoId: item.productoId,
      );

      _saveCarrito();
      notifyListeners();
    }
  }

  /// Decrementa la cantidad de un item del carrito
  ///
  /// Si la cantidad llega a 0, elimina el item
  void decrementarCantidad(String itemId) {
    final index = _carrito.items.indexWhere((item) => item.id == itemId);

    if (index != -1) {
      final item = _carrito.items[index];

      if (item.cantidad > 1) {
        _carrito.items[index] = ItemCarrito(
          id: item.id,
          nombre: item.nombre,
          precio: item.precio,
          cantidad: item.cantidad - 1,
          imagenUrl: item.imagenUrl,
          productoId: item.productoId,
        );
      } else {
        // Si la cantidad es 1, eliminar el item
        _carrito.eliminarItem(itemId);
      }

      _saveCarrito();
      notifyListeners();
    }
  }

  /// Actualiza la cantidad de un item específico
  void actualizarCantidad(String itemId, int nuevaCantidad) {
    if (nuevaCantidad <= 0) {
      eliminarItem(itemId);
      return;
    }

    final index = _carrito.items.indexWhere((item) => item.id == itemId);

    if (index != -1) {
      final item = _carrito.items[index];
      _carrito.items[index] = ItemCarrito(
        id: item.id,
        nombre: item.nombre,
        precio: item.precio,
        cantidad: nuevaCantidad,
        imagenUrl: item.imagenUrl,
        productoId: item.productoId,
      );

      _saveCarrito();
      notifyListeners();
    }
  }

  /// Elimina un item del carrito
  void eliminarItem(String itemId) {
    _carrito.eliminarItem(itemId);
    _saveCarrito();
    notifyListeners();
  }

  /// Limpia todo el carrito
  void limpiarCarrito() {
    _carrito.items.clear();
    _saveCarrito();
    notifyListeners();
  }

  /// Verifica si un producto está en el carrito
  bool productoEnCarrito(int productoId) {
    return _carrito.items.any((item) => item.productoId == productoId);
  }

  /// Obtiene la cantidad de un producto específico en el carrito
  int getCantidadProducto(int productoId) {
    final item = _carrito.items.firstWhere(
      (item) => item.productoId == productoId,
      orElse: () => ItemCarrito(
        id: '',
        nombre: '',
        precio: 0,
        cantidad: 0,
        productoId: 0,
      ),
    );
    return item.cantidad;
  }

  /// Obtiene un item específico por su ID
  ItemCarrito? getItem(String itemId) {
    try {
      return _carrito.items.firstWhere((item) => item.id == itemId);
    } catch (e) {
      return null;
    }
  }

  /// Calcula el subtotal de un item específico
  double getSubtotalItem(String itemId) {
    final item = getItem(itemId);
    if (item != null) {
      return item.precio * item.cantidad;
    }
    return 0.0;
  }

  /// Guarda el carrito en SharedPreferences
  Future<void> _saveCarrito() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final itemsJson = _carrito.items.map((item) => item.toJson()).toList();
      await prefs.setString('carrito', jsonEncode(itemsJson));
    } catch (e) {
      print('Error al guardar carrito: $e');
    }
  }

  /// Carga el carrito desde SharedPreferences
  Future<void> _loadCarrito() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final carritoString = prefs.getString('carrito');

      if (carritoString != null) {
        final List<dynamic> itemsJson = jsonDecode(carritoString);
        _carrito.items = itemsJson
            .map((json) => ItemCarrito.fromJson(json))
            .toList();
        notifyListeners();
      }
    } catch (e) {
      print('Error al cargar carrito: $e');
    }
  }

  /// Recarga el carrito desde el almacenamiento
  Future<void> reloadCarrito() async {
    await _loadCarrito();
  }
}

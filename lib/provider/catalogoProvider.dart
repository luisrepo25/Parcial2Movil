import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../api/catalogoApi.dart';
import '../model/Producto.dart';

enum CatalogoStatus { initial, loading, loaded, error }

class CatalogoProvider extends ChangeNotifier {
  final CatalogoApi _catalogoApi = CatalogoApi();

  CatalogoStatus _status = CatalogoStatus.initial;
  List<Producto> _productos = [];
  PaginationInfo? _pagination;
  String? _errorMessage;

  // Filtros actuales
  int _currentPage = 1;
  int? _selectedCategoriaId;
  int? _selectedMarcaId;

  // Getters
  CatalogoStatus get status => _status;
  List<Producto> get productos => _productos;
  PaginationInfo? get pagination => _pagination;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == CatalogoStatus.loading;
  bool get hasError => _status == CatalogoStatus.error;
  bool get isEmpty => _productos.isEmpty && _status == CatalogoStatus.loaded;
  int get currentPage => _currentPage;
  int? get selectedCategoriaId => _selectedCategoriaId;
  int? get selectedMarcaId => _selectedMarcaId;

  // Información de paginación
  bool get hasNextPage => _pagination?.hasNext ?? false;
  bool get hasPreviousPage => _pagination?.hasPrevious ?? false;
  int get totalProductos => _pagination?.total ?? 0;
  int get totalPages => _pagination?.pages ?? 0;

  /// Carga los productos con los filtros actuales
  Future<void> loadProductos({
    int page = 1,
    int perPage = 12,
    int? categoriaId,
    int? marcaId,
    bool append = false, // Para cargar más (infinite scroll)
  }) async {
    // Si estamos agregando productos (scroll infinito), no cambiar el estado a loading
    if (!append) {
      _status = CatalogoStatus.loading;
      _errorMessage = null;
      _productos = [];
    }

    _currentPage = page;
    if (categoriaId != null) _selectedCategoriaId = categoriaId;
    if (marcaId != null) _selectedMarcaId = marcaId;

    notifyListeners();

    try {
      final response = await _catalogoApi.getProductos(
        page: page,
        perPage: perPage,
        categoriaId: _selectedCategoriaId,
        marcaId: _selectedMarcaId,
      );

      final catalogoResponse = CatalogoResponse.fromJson(response.data);

      if (catalogoResponse.ok) {
        if (append) {
          // Agregar productos a la lista existente (infinite scroll)
          _productos.addAll(catalogoResponse.productos);
        } else {
          // Reemplazar productos
          _productos = catalogoResponse.productos;
        }
        _pagination = catalogoResponse.pagination;
        _status = CatalogoStatus.loaded;
        _errorMessage = null;
      } else {
        _status = CatalogoStatus.error;
        _errorMessage = 'Error al cargar productos';
      }
    } on DioException catch (e) {
      _status = CatalogoStatus.error;

      if (e.response != null) {
        final data = e.response?.data;
        if (data is Map && data.containsKey('message')) {
          _errorMessage = data['message'];
        } else if (data is Map && data.containsKey('error')) {
          _errorMessage = data['error'];
        } else {
          _errorMessage = 'Error: ${e.response?.statusCode}';
        }
      } else {
        _errorMessage = 'Error de conexión. Verifica tu internet.';
      }
    } catch (e) {
      _status = CatalogoStatus.error;
      _errorMessage = 'Error inesperado: ${e.toString()}';
    } finally {
      notifyListeners();
    }
  }

  /// Carga la siguiente página de productos
  Future<void> loadNextPage() async {
    if (hasNextPage && !isLoading) {
      await loadProductos(page: _currentPage + 1, append: true);
    }
  }

  /// Carga la página anterior de productos
  Future<void> loadPreviousPage() async {
    if (hasPreviousPage && !isLoading && _currentPage > 1) {
      await loadProductos(page: _currentPage - 1);
    }
  }

  /// Recarga los productos (pull to refresh)
  Future<void> refreshProductos() async {
    await loadProductos(page: 1);
  }

  /// Filtra productos por categoría
  Future<void> filterByCategoria(int? categoriaId) async {
    _selectedCategoriaId = categoriaId;
    await loadProductos(page: 1);
  }

  /// Filtra productos por marca
  Future<void> filterByMarca(int? marcaId) async {
    _selectedMarcaId = marcaId;
    await loadProductos(page: 1);
  }

  /// Limpia todos los filtros
  Future<void> clearFilters() async {
    _selectedCategoriaId = null;
    _selectedMarcaId = null;
    await loadProductos(page: 1);
  }

  /// Obtiene un producto por su ID de la lista actual
  Producto? getProductoById(int id) {
    try {
      return _productos.firstWhere((producto) => producto.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Limpia el mensaje de error
  void clearError() {
    _errorMessage = null;
    if (_status == CatalogoStatus.error) {
      _status = CatalogoStatus.initial;
    }
    notifyListeners();
  }

  /// Reinicia el provider al estado inicial
  void reset() {
    _status = CatalogoStatus.initial;
    _productos = [];
    _pagination = null;
    _errorMessage = null;
    _currentPage = 1;
    _selectedCategoriaId = null;
    _selectedMarcaId = null;
    notifyListeners();
  }
}

import 'package:dio/dio.dart';
import 'config.dart';
import '../model/Producto.dart';

class CatalogoApi {
  final Dio _dio = ApiConfig.dio;

  /// Obtiene el catálogo de productos con paginación
  ///
  /// Parámetros opcionales:
  /// - [page]: Número de página (por defecto 1)
  /// - [perPage]: Productos por página (por defecto 12)
  /// - [categoriaId]: Filtrar por categoría
  /// - [marcaId]: Filtrar por marca
  ///
  /// Retorna un [Response] con la estructura:
  /// ```json
  /// {
  ///   "ok": true,
  ///   "productos": [...],
  ///   "pagination": {...}
  /// }
  /// ```
  Future<Response> getProductos({
    int page = 1,
    int perPage = 12,
    int? categoriaId,
    int? marcaId,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'page': page,
        'per_page': perPage,
      };

      if (categoriaId != null) {
        queryParameters['categoria_id'] = categoriaId;
      }

      if (marcaId != null) {
        queryParameters['marca_id'] = marcaId;
      }

      final response = await _dio.get(
        '/catalogo/productos/',
        queryParameters: queryParameters,
      );

      return response;
    } on DioException catch (e) {
      if (e.response != null) {
        throw Exception('Error al obtener productos: ${e.response?.data}');
      } else {
        throw Exception('Error de conexión: ${e.message}');
      }
    }
  }
}

// Modelo para mapear la respuesta del catálogo
class CatalogoResponse {
  final bool ok;
  final List<Producto> productos;
  final PaginationInfo pagination;

  CatalogoResponse({
    required this.ok,
    required this.productos,
    required this.pagination,
  });

  factory CatalogoResponse.fromJson(Map<String, dynamic> json) {
    return CatalogoResponse(
      ok: json['ok'] ?? false,
      productos: (json['productos'] as List)
          .map((producto) => Producto.fromJson(producto))
          .toList(),
      pagination: PaginationInfo.fromJson(json['pagination']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ok': ok,
      'productos': productos.map((p) => p.toJson()).toList(),
      'pagination': pagination.toJson(),
    };
  }
}

// Modelo para la información de paginación
class PaginationInfo {
  final int total;
  final int pages;
  final int currentPage;
  final bool hasNext;
  final bool hasPrevious;
  final int perPage;

  PaginationInfo({
    required this.total,
    required this.pages,
    required this.currentPage,
    required this.hasNext,
    required this.hasPrevious,
    required this.perPage,
  });

  factory PaginationInfo.fromJson(Map<String, dynamic> json) {
    return PaginationInfo(
      total: json['total'],
      pages: json['pages'],
      currentPage: json['current_page'],
      hasNext: json['has_next'],
      hasPrevious: json['has_previous'],
      perPage: json['per_page'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'pages': pages,
      'current_page': currentPage,
      'has_next': hasNext,
      'has_previous': hasPrevious,
      'per_page': perPage,
    };
  }
}

import 'package:smartsales_app/model/Categoria.dart';
import 'package:smartsales_app/model/Marca.dart';

class Producto {
  final int id;
  final String nombre;
  final String descripcion;
  final int stock;
  final String imagen_url;
  final double precio;
  final Marca marca;
  final Categoria categoria;
  Producto({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.stock,
    required this.imagen_url,
    required this.precio,
    required this.marca,
    required this.categoria,
  });
  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['id'],
      nombre: json['nombre'],
      descripcion: json['descripcion'],
      stock: json['stock'],
      imagen_url: json['imagen_url'],
      precio: json['precio'].toDouble(),
      marca: Marca.fromJson(json['marca']),
      categoria: Categoria.fromJson(json['categoria']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'stock': stock,
      'imagen_url': imagen_url,
      'precio': precio,
      'marca': marca.toJson(),
      'categoria': categoria.toJson(),
    };
  }
}

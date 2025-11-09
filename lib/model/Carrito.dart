class Carrito {
  List<ItemCarrito> items = [];

  void agregarItem(ItemCarrito item) {
    items.add(item);
  }

  void eliminarItem(String id) {
    items.removeWhere((item) => item.id == id);
  }

  double calcularTotal() {
    return items.fold(
      0,
      (total, item) => total + (item.precio * item.cantidad),
    );
  }
}

class ItemCarrito {
  final String id;
  final String nombre;
  final double precio;
  final int cantidad;
  final String? imagenUrl;
  final int productoId;

  ItemCarrito({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.cantidad,
    this.imagenUrl,
    required this.productoId,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'precio': precio,
      'cantidad': cantidad,
      'imagenUrl': imagenUrl,
      'productoId': productoId,
    };
  }

  factory ItemCarrito.fromJson(Map<String, dynamic> json) {
    return ItemCarrito(
      id: json['id'],
      nombre: json['nombre'],
      precio: json['precio'].toDouble(),
      cantidad: json['cantidad'],
      imagenUrl: json['imagenUrl'],
      productoId: json['productoId'],
    );
  }
}

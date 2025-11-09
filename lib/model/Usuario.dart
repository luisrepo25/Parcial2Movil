//crear mi modelo de usario
class Usuario {
  final String id;
  final String nombre;
  final String email;
  final String fcmtoken;

  Usuario({
    required this.id,
    required this.nombre,
    required this.email,
    required this.fcmtoken,
  });

  // Método para crear una instancia de Usuario desde un mapa (JSON)
  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'],
      nombre: json['nombre'],
      email: json['email'],
      fcmtoken: json['fcmtoken'],
    );
  }

  // Método para convertir una instancia de Usuario a un mapa (JSON)
  Map<String, dynamic> toJson() {
    return {'id': id, 'nombre': nombre, 'email': email, 'fcmtoken': fcmtoken};
  }
}

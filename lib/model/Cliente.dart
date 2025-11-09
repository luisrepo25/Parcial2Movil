//Modelo Cliente qque es un clase hijo de Usuario

import 'Usuario.dart';

class Cliente extends Usuario {
  final String apellidoMaterno;
  final String apellidoPaterno;
  final String ci;
  final String telefono;

  Cliente({
    required String id,
    required String nombre,
    required String email,
    required String fcmtoken,
    required this.apellidoMaterno,
    required this.apellidoPaterno,
    required this.ci,
    required this.telefono,
  }) : super(id: id, nombre: nombre, email: email, fcmtoken: fcmtoken);

  // Método para crear una instancia de Cliente desde un mapa (JSON)
  factory Cliente.fromJson(Map<String, dynamic> json) {
    return Cliente(
      id: json['id'],
      nombre: json['nombre'],
      email: json['email'],
      fcmtoken: json['fcmtoken'],
      apellidoMaterno: json['apellidoMaterno'],
      apellidoPaterno: json['apellidoPaterno'],
      ci: json['ci'],
      telefono: json['telefono'],
    );
  }

  // Método para convertir una instancia de Cliente a un mapa (JSON)
  @override
  Map<String, dynamic> toJson() {
    final data = super.toJson();
    data.addAll({
      'apellidoMaterno': apellidoMaterno,
      'apellidoPaterno': apellidoPaterno,
      'ci': ci,
      'telefono': telefono,
    });
    return data;
  }
}

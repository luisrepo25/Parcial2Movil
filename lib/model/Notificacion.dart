class Notificacion {
  final String id;
  final String titulo;
  final String mensaje;
  final bool leido;
  Notificacion({
    required this.id,
    required this.titulo,
    required this.mensaje,
    required this.leido,
  });

  factory Notificacion.fromJson(Map<String, dynamic> json) {
    return Notificacion(
      id: json['id'],
      titulo: json['titulo'],
      mensaje: json['mensaje'],
      leido: json['leido'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'titulo': titulo, 'mensaje': mensaje, 'leido': leido};
  }
}

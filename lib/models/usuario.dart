class Usuario {
  final String id;
  final String? nombreCompleto;
  final bool isAdmin;

  Usuario({required this.id, this.nombreCompleto, this.isAdmin = false});

  factory Usuario.fromMap(Map<String, dynamic> map) {
    return Usuario(
      id: map['id'],
      nombreCompleto: map['nombre_completo'],
      isAdmin: map['is_admin'] ?? false,
    );
  }
}

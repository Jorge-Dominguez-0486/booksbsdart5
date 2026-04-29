class Genero {
  final int id;
  final String nombreGenero;
  final String? descripcionGenero; // <- Campo agregado

  Genero({
    required this.id,
    required this.nombreGenero,
    this.descripcionGenero, // <- Agregado al constructor
  });

  factory Genero.fromMap(Map<String, dynamic> map) {
    return Genero(
      id: map['id'],
      nombreGenero: map['nombre_genero'],
      descripcionGenero: map['descripcion_genero'], // <- Mapeado desde Supabase
    );
  }
}

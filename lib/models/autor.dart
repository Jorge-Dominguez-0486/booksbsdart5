class Autor {
  final int id;
  final String nombreAutor;
  final String? biografia; // <- Campo agregado
  final String? foto;

  Autor({
    required this.id,
    required this.nombreAutor,
    this.biografia, // <- Agregado al constructor
    this.foto,
  });

  factory Autor.fromMap(Map<String, dynamic> map) {
    return Autor(
      id: map['id'],
      nombreAutor: map['nombre_autor'],
      biografia: map['biografia'], // <- Mapeado desde Supabase
      foto: map['foto'],
    );
  }
}

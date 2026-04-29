class ContenidoLibro {
  final int id;
  final int libroId;
  final String tipoContenido;
  final String archivo;
  final int orden;

  ContenidoLibro({
    required this.id,
    required this.libroId,
    required this.tipoContenido,
    required this.archivo,
    required this.orden,
  });

  factory ContenidoLibro.fromMap(Map<String, dynamic> map) {
    return ContenidoLibro(
      id: map['id'],
      libroId: map['libro_id'],
      tipoContenido: map['tipo_contenido'],
      archivo: map['archivo'],
      orden: map['orden'] ?? 1,
    );
  }
}
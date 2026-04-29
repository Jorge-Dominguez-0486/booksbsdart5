import 'autor.dart';
import 'genero.dart';

class Libro {
  final int id;
  final String titulo;
  final String? descripcion;
  final double precio;
  final String? portada;
  final String estadoPublicacion;
  final String formato;
  final String? fechaLanzamiento;
  final int? duracionMinutos;
  List<Autor> autores;
  List<Genero> generos;

  Libro({
    required this.id,
    required this.titulo,
    this.descripcion,
    required this.precio,
    this.portada,
    required this.estadoPublicacion,
    required this.formato,
    this.fechaLanzamiento,
    this.duracionMinutos,
    this.autores = const [],
    this.generos = const [],
  });

  factory Libro.fromMap(Map<String, dynamic> map) {
    return Libro(
      id: map['id'],
      titulo: map['titulo'],
      descripcion: map['descripcion'],
      precio: (map['precio'] as num).toDouble(),
      portada: map['portada'],
      estadoPublicacion: map['estado_publicacion'] ?? 'disponible',
      formato: map['formato'] ?? 'ebook',
      fechaLanzamiento: map['fecha_lanzamiento'],
      duracionMinutos: map['duracion_minutos'],
    );
  }
}
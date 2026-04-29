import 'libro.dart';

class CarritoItem {
  final Libro libro;

  // Agregamos estos atajos (getters) para que la pantalla de confirmación pueda leerlos
  int get libroId => libro.id;
  String get titulo => libro.titulo;
  double get precio => libro.precio;

  CarritoItem({required this.libro});
}

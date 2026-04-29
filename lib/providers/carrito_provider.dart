import 'package:flutter/material.dart';
import '../models/carrito_item.dart';
import '../models/libro.dart';

class CarritoProvider extends ChangeNotifier {
  final Map<int, CarritoItem> _items = {};

  Map<int, CarritoItem> get items => _items;

  int get cantidad => _items.length;

  double get subtotal =>
      _items.values.fold(0, (sum, item) => sum + item.precio);

  double get iva => double.parse((subtotal * 0.16).toStringAsFixed(2));

  double get total => double.parse((subtotal + iva).toStringAsFixed(2));

  bool contiene(int libroId) => _items.containsKey(libroId);

  void agregar(Libro libro) {
    if (!_items.containsKey(libro.id)) {
      _items[libro.id] = CarritoItem(libro: libro);
      notifyListeners();
    }
  }

  void eliminar(int libroId) {
    _items.remove(libroId);
    notifyListeners();
  }

  void limpiar() {
    _items.clear();
    notifyListeners();
  }
}
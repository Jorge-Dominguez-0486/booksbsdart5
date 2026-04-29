import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../models/libro.dart';
import '../../providers/carrito_provider.dart';
import '../carrito/carrito_screen.dart';

class LibroDetalleScreen extends StatelessWidget {
  final Libro libro;
  const LibroDetalleScreen({super.key, required this.libro});

  @override
  Widget build(BuildContext context) {
    final carrito = context.watch<CarritoProvider>();
    final yaEnCarrito = carrito.contiene(libro.id);

    return Scaffold(
      appBar: AppBar(title: Text(libro.titulo)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: libro.portada != null
                    ? Image.network(libro.portada!,
                        height: 260, fit: BoxFit.cover)
                    : const Icon(Icons.book, size: 80),
              ),
            ),
            const SizedBox(height: 20),
            Text(libro.titulo,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('\$${libro.precio.toStringAsFixed(2)}',
                style: TextStyle(
                    fontSize: 20,
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Chip(label: Text(libro.formato.toUpperCase())),
            const SizedBox(height: 16),
            if (libro.descripcion != null) ...[
              const Text('Descripción',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(libro.descripcion!,
                  style: const TextStyle(fontSize: 14, height: 1.5)),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: yaEnCarrito
                    ? () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const CarritoScreen()))
                    : () {
                        carrito.agregar(libro);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                '${libro.titulo} agregado al carrito'),
                            action: SnackBarAction(
                              label: 'Ver carrito',
                              onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          const CarritoScreen())),
                            ),
                          ),
                        );
                      },
                icon: Icon(yaEnCarrito
                    ? Icons.shopping_cart_checkout
                    : Icons.shopping_cart),
                label: Text(
                    yaEnCarrito ? 'Ver carrito' : 'Agregar al carrito'),
                style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/libro.dart';

class ProximoDetalleScreen extends StatelessWidget {
  final Libro libro;
  const ProximoDetalleScreen({super.key, required this.libro});

  @override
  Widget build(BuildContext context) {
    final nombresAutores = libro.autores.map((a) => a.nombreAutor).join(', ');

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del Lanzamiento')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: libro.portada != null
                  ? CachedNetworkImage(
                      imageUrl: libro.portada!,
                      height: 300,
                      fit: BoxFit.cover,
                    )
                  : const Icon(Icons.book, size: 100),
            ),
            const SizedBox(height: 24),
            Text(
              libro.titulo,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Por $nombresAutores',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_month, color: Colors.orange),
                  const SizedBox(width: 8),
                  Text(
                    'Disponible el: ${libro.fechaLanzamiento ?? "Fecha por confirmar"}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.deepOrange,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Sinopsis',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              libro.descripcion ?? 'Sin descripción disponible.',
              style: const TextStyle(fontSize: 15, height: 1.5),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: null, // El null deshabilita el botón porque aún no sale
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              disabledBackgroundColor: Colors.grey.shade300,
            ),
            child: const Text(
              'Aún no disponible para compra',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/supabase_config.dart';
import '../../models/libro.dart';
import '../../models/autor.dart';
import 'proximo_detalle_screen.dart'; // Crearemos este archivo a continuación

class ProximosScreen extends StatefulWidget {
  const ProximosScreen({super.key});
  @override
  State<ProximosScreen> createState() => _ProximosScreenState();
}

class _ProximosScreenState extends State<ProximosScreen> {
  List<Libro> _librosProximos = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargarProximos();
  }

  Future<void> _cargarProximos() async {
    try {
      // Filtramos por 'proximamente' y ordenamos por fecha de lanzamiento
      final res = await supabase
          .from('libros')
          .select('*, libro_autores(autores(*))')
          .eq('estado_publicacion', 'proximamente')
          .order('fecha_lanzamiento', ascending: true);

      List<Libro> libros = (res as List).map((l) {
        final libro = Libro.fromMap(l);
        final autoresRaw = l['libro_autores'] as List? ?? [];
        libro.autores = autoresRaw
            .map((relacion) => relacion['autores'])
            .where((a) => a != null)
            .map<Autor>((a) => Autor.fromMap(a as Map<String, dynamic>))
            .toList();
        return libro;
      }).toList();

      if (mounted) setState(() => _librosProximos = libros);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Próximos Lanzamientos'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _librosProximos.isEmpty
          ? const Center(child: Text('No hay próximos lanzamientos por ahora.'))
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.62,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: _librosProximos.length,
              itemBuilder: (context, i) =>
                  _ProximoCard(libro: _librosProximos[i]),
            ),
    );
  }
}

class _ProximoCard extends StatelessWidget {
  final Libro libro;
  const _ProximoCard({required this.libro});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProximoDetalleScreen(libro: libro)),
      ),
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: libro.portada != null
                  ? CachedNetworkImage(
                      imageUrl: libro.portada!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      placeholder: (_, __) =>
                          const Center(child: CircularProgressIndicator()),
                      errorWidget: (_, __, ___) =>
                          const Icon(Icons.book, size: 60),
                    )
                  : const Center(child: Icon(Icons.book, size: 60)),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    libro.titulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  // En lugar de precio, mostramos la fecha
                  Text(
                    'Sale: ${libro.fechaLanzamiento ?? "Pronto"}',
                    style: const TextStyle(
                      color: Colors.deepOrange,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import '../../core/supabase_config.dart';
import '../../models/libro.dart';
import '../../models/contenido_libro.dart';

class LeerLibroScreen extends StatefulWidget {
  final Libro libro;
  const LeerLibroScreen({super.key, required this.libro});
  @override
  State<LeerLibroScreen> createState() => _LeerLibroScreenState();
}

class _LeerLibroScreenState extends State<LeerLibroScreen> {
  List<ContenidoLibro> _paginas = [];
  int _paginaActual = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargarPaginas();
  }

  Future<void> _cargarPaginas() async {
    try {
      final res = await supabase
          .from('contenido_libros')
          .select()
          .eq('libro_id', widget.libro.id)
          .eq('tipo_contenido', 'imagen')
          .order('orden');

      setState(() {
        _paginas = (res as List)
            .map((p) => ContenidoLibro.fromMap(p))
            .toList();
      });
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _irPagina(int nueva) {
    if (nueva >= 0 && nueva < _paginas.length) {
      setState(() => _paginaActual = nueva);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = _paginas.length;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(widget.libro.titulo,
            style: const TextStyle(fontSize: 15)),
        actions: [
          if (total > 0)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: Text(
                  '${_paginaActual + 1} / $total',
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : total == 0
              ? const Center(
                  child: Text('Este libro no tiene páginas aún',
                      style: TextStyle(color: Colors.white)))
              : Column(
                  children: [
                    // Visor de página
                    Expanded(
                      child: PhotoView(
                        imageProvider: NetworkImage(
                            _paginas[_paginaActual].archivo),
                        minScale: PhotoViewComputedScale.contained,
                        maxScale: PhotoViewComputedScale.covered * 2.5,
                        backgroundDecoration: const BoxDecoration(
                            color: Colors.black),
                        loadingBuilder: (_, __) => const Center(
                            child: CircularProgressIndicator(
                                color: Colors.white)),
                      ),
                    ),
                    // Controles de navegación
                    Container(
                      color: Colors.black,
                      padding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 16),
                      child: Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          // Anterior
                          ElevatedButton.icon(
                            onPressed: _paginaActual > 0
                                ? () => _irPagina(_paginaActual - 1)
                                : null,
                            icon: const Icon(Icons.arrow_back),
                            label: const Text('Anterior'),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey[800],
                                foregroundColor: Colors.white),
                          ),
                          // Slider de páginas
                          Expanded(
                            child: Slider(
                              value: _paginaActual.toDouble(),
                              min: 0,
                              max: (total - 1).toDouble(),
                              divisions: total > 1 ? total - 1 : 1,
                              activeColor: Colors.white,
                              inactiveColor: Colors.grey,
                              onChanged: (v) =>
                                  _irPagina(v.round()),
                            ),
                          ),
                          // Siguiente
                          ElevatedButton.icon(
                            onPressed: _paginaActual < total - 1
                                ? () => _irPagina(_paginaActual + 1)
                                : null,
                            icon: const Icon(Icons.arrow_forward),
                            label: const Text('Siguiente'),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey[800],
                                foregroundColor: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}
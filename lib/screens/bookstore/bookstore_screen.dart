import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/supabase_config.dart';
import '../../models/libro.dart';
import '../../models/genero.dart';
import '../../models/autor.dart';
import 'libro_detalle_screen.dart';
import '../proximos/proximos_screen.dart'; // Importación de la nueva pantalla

class BookstoreScreen extends StatefulWidget {
  const BookstoreScreen({super.key});
  @override
  State<BookstoreScreen> createState() => _BookstoreScreenState();
}

class _BookstoreScreenState extends State<BookstoreScreen> {
  List<Libro> _libros = [];
  List<Genero> _generos = [];
  int? _generoActivo;
  String _busqueda = '';
  bool _loading = true;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() => _loading = true);
    try {
      // Cargar géneros
      final generosRes = await supabase.from('generos').select();
      _generos = (generosRes as List).map((g) => Genero.fromMap(g)).toList();

      await _cargarLibros();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al cargar datos: $e')));
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _cargarLibros() async {
    try {
      var query = supabase
          .from('libros')
          .select('*, libro_autores(autores(*))')
          .eq('estado_publicacion', 'disponible')
          .order('id', ascending: false);

      final res = await query;

      // Mapeo con tipos explícitos
      List<Libro> libros = (res as List).map((l) {
        final libro = Libro.fromMap(l);

        // Procesar autores anidados de la relación muchos a muchos
        final autoresRaw = l['libro_autores'] as List? ?? [];

        libro.autores = autoresRaw
            .map((relacion) => relacion['autores'])
            .where((a) => a != null)
            .map<Autor>((a) => Autor.fromMap(a as Map<String, dynamic>))
            .toList();

        return libro;
      }).toList();

      // Filtro por género (lógica local)
      if (_generoActivo != null) {
        final relRes = await supabase
            .from('libro_generos')
            .select('libro_id')
            .eq('genero_id', _generoActivo!);
        final ids = (relRes as List).map((r) => r['libro_id']).toSet();
        libros = libros.where((l) => ids.contains(l.id)).toList();
      }

      // Filtro por búsqueda
      if (_busqueda.isNotEmpty) {
        libros = libros.where((l) {
          final tituloMatch = l.titulo.toLowerCase().contains(
            _busqueda.toLowerCase(),
          );
          final autorMatch = l.autores.any(
            (a) =>
                a.nombreAutor.toLowerCase().contains(_busqueda.toLowerCase()),
          );
          return tituloMatch || autorMatch;
        }).toList();
      }

      if (mounted) setState(() => _libros = libros);
    } catch (e) {
      debugPrint('Error en _cargarLibros: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookstore'),
        actions: [
          // BOTÓN NUEVO: Navega a Próximos Lanzamientos
          IconButton(
            icon: const Icon(Icons.upcoming, color: Colors.deepPurple),
            tooltip: 'Próximos Lanzamientos',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProximosScreen()),
              );
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Buscar por título o autor...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (v) {
                _busqueda = v;
                _cargarLibros();
              },
            ),
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Filtros de géneros
                SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: const Text('Todos'),
                          selected: _generoActivo == null,
                          onSelected: (_) {
                            setState(() => _generoActivo = null);
                            _cargarLibros();
                          },
                        ),
                      ),
                      ..._generos.map(
                        (g) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(g.nombreGenero),
                            selected: _generoActivo == g.id,
                            onSelected: (_) {
                              setState(() => _generoActivo = g.id);
                              _cargarLibros();
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Grid de libros
                Expanded(
                  child: _libros.isEmpty
                      ? const Center(child: Text('No se encontraron libros'))
                      : GridView.builder(
                          padding: const EdgeInsets.all(12),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.62,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                          itemCount: _libros.length,
                          itemBuilder: (context, i) =>
                              _LibroCard(libro: _libros[i]),
                        ),
                ),
              ],
            ),
    );
  }
}

class _LibroCard extends StatelessWidget {
  final Libro libro;
  const _LibroCard({required this.libro});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => LibroDetalleScreen(libro: libro)),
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
                  Text(
                    '\$${libro.precio.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    libro.formato.toUpperCase(),
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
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

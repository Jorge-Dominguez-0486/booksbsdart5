import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/supabase_config.dart';
import '../../models/libro.dart';
import 'leer_libro_screen.dart';
import 'audio_player_screen.dart';

class MisLibrosScreen extends StatefulWidget {
  const MisLibrosScreen({super.key});
  @override
  State<MisLibrosScreen> createState() => _MisLibrosScreenState();
}

class _MisLibrosScreenState extends State<MisLibrosScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Libro> _ebooks = [];
  List<Libro> _audiobooks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _cargarBiblioteca();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _cargarBiblioteca() async {
    setState(() => _loading = true);
    try {
      final usuario = supabase.auth.currentUser;
      if (usuario == null) return;

      final res = await supabase
          .from('biblioteca_usuarios')
          .select('libro_id, libros(*)')
          .eq('usuario_id', usuario.id);

      final libros = (res as List)
          .map((r) => Libro.fromMap(r['libros']))
          .toList();

      setState(() {
        _ebooks = libros.where((l) => l.formato == 'ebook').toList();
        _audiobooks =
            libros.where((l) => l.formato == 'audiobook').toList();
      });
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Libros'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.menu_book), text: 'Ebooks'),
            Tab(icon: Icon(Icons.headphones), text: 'Audiobooks'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _ListaLibros(
                  libros: _ebooks,
                  onTap: (libro) => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            LeerLibroScreen(libro: libro)),
                  ),
                ),
                _ListaLibros(
                  libros: _audiobooks,
                  onTap: (libro) => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            AudioPlayerScreen(libro: libro)),
                  ),
                ),
              ],
            ),
    );
  }
}

class _ListaLibros extends StatelessWidget {
  final List<Libro> libros;
  final void Function(Libro) onTap;

  const _ListaLibros({required this.libros, required this.onTap});

  @override
  Widget build(BuildContext context) {
    if (libros.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.library_books_outlined, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text('No tienes libros aquí todavía',
                style: TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.65,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: libros.length,
      itemBuilder: (context, i) {
        final libro = libros[i];
        return GestureDetector(
          onTap: () => onTap(libro),
          child: Card(
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: libro.portada != null
                      ? CachedNetworkImage(
                          imageUrl: libro.portada!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          placeholder: (_, __) => const Center(
                              child: CircularProgressIndicator()),
                          errorWidget: (_, __, ___) =>
                              const Icon(Icons.book, size: 60),
                        )
                      : const Center(
                          child: Icon(Icons.book, size: 60)),
                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(libro.titulo,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            libro.formato == 'ebook'
                                ? Icons.menu_book
                                : Icons.headphones,
                            size: 14,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            libro.formato == 'ebook'
                                ? 'Leer'
                                : 'Escuchar',
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
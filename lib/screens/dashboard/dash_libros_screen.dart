import 'package:flutter/material.dart';
import '../../core/supabase_config.dart';
import '../../models/libro.dart';
import 'dash_form_libro_screen.dart';

class DashLibrosScreen extends StatefulWidget {
  const DashLibrosScreen({super.key});
  @override
  State<DashLibrosScreen> createState() => _DashLibrosScreenState();
}

class _DashLibrosScreenState extends State<DashLibrosScreen> {
  List<Libro> _libros = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargarLibros();
  }

  Future<void> _cargarLibros() async {
    setState(() => _loading = true);
    try {
      final res = await supabase
          .from('libros')
          .select()
          .order('id', ascending: false);
      setState(() {
        _libros = (res as List).map((l) => Libro.fromMap(l)).toList();
      });
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _eliminarLibro(int id) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar libro'),
        content: const Text('¿Estás seguro? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await supabase.from('libros').delete().eq('id', id);
      _cargarLibros();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestionar Libros')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DashFormLibroScreen()),
          );
          _cargarLibros();
        },
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _libros.isEmpty
          ? const Center(child: Text('No hay libros'))
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: _libros.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, i) {
                final libro = _libros[i];
                return ListTile(
                  leading: libro.portada != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.network(
                            libro.portada!,
                            width: 40,
                            height: 55,
                            fit: BoxFit.cover,
                          ),
                        )
                      : const Icon(Icons.book, size: 40),
                  title: Text(
                    libro.titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '\$${libro.precio.toStringAsFixed(2)} · ${libro.formato} · ${libro.estadoPublicacion}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DashFormLibroScreen(libro: libro),
                            ),
                          );
                          _cargarLibros();
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _eliminarLibro(libro.id),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

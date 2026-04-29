import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/supabase_config.dart';
import '../../models/autor.dart';
import 'dash_form_autor_screen.dart';

class DashAutoresScreen extends StatefulWidget {
  const DashAutoresScreen({super.key});

  @override
  State<DashAutoresScreen> createState() => _DashAutoresScreenState();
}

class _DashAutoresScreenState extends State<DashAutoresScreen> {
  List<Autor> _autores = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargarAutores();
  }

  Future<void> _cargarAutores() async {
    setState(() => _loading = true);
    try {
      final res = await supabase
          .from('autores')
          .select()
          .order('nombre_autor', ascending: true);
      final autores = (res as List).map((a) => Autor.fromMap(a)).toList();
      if (mounted) setState(() => _autores = autores);
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _borrarAutor(Autor autor) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Autor'),
        content: Text('¿Seguro que deseas eliminar a ${autor.nombreAutor}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Eliminar',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      await supabase.from('autores').delete().eq('id', autor.id);
      _cargarAutores();
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Autor eliminado')));
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Autores'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _autores.isEmpty
          ? const Center(child: Text('No hay autores registrados.'))
          : ListView.builder(
              itemCount: _autores.length,
              itemBuilder: (context, i) {
                final a = _autores[i];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.teal.shade100,
                      backgroundImage: a.foto != null
                          ? CachedNetworkImageProvider(a.foto!)
                          : null,
                      child: a.foto == null
                          ? const Icon(Icons.person, color: Colors.teal)
                          : null,
                    ),
                    title: Text(
                      a.nombreAutor,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      a.biografia ?? 'Sin biografía',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () async {
                            final recargar = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DashFormAutorScreen(autor: a),
                              ),
                            );
                            if (recargar == true) _cargarAutores();
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _borrarAutor(a),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.teal,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          final recargar = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DashFormAutorScreen()),
          );
          if (recargar == true) _cargarAutores();
        },
      ),
    );
  }
}

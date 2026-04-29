import 'package:flutter/material.dart';
import '../../core/supabase_config.dart';
import '../../models/genero.dart';
import 'dash_form_genero_screen.dart';

class DashGenerosScreen extends StatefulWidget {
  const DashGenerosScreen({super.key});

  @override
  State<DashGenerosScreen> createState() => _DashGenerosScreenState();
}

class _DashGenerosScreenState extends State<DashGenerosScreen> {
  List<Genero> _generos = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargarGeneros();
  }

  Future<void> _cargarGeneros() async {
    setState(() => _loading = true);
    try {
      final res = await supabase
          .from('generos')
          .select()
          .order('nombre_genero', ascending: true);
      final generos = (res as List).map((g) => Genero.fromMap(g)).toList();
      if (mounted) setState(() => _generos = generos);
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

  Future<void> _borrarGenero(Genero genero) async {
    // Diálogo de confirmación antes de borrar
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Género'),
        content: Text(
          '¿Estás seguro de eliminar el género "${genero.nombreGenero}"?',
        ),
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
      await supabase.from('generos').delete().eq('id', genero.id);
      _cargarGeneros(); // Recargamos la lista
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Género eliminado')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al eliminar: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Géneros'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _generos.isEmpty
          ? const Center(child: Text('No hay géneros registrados.'))
          : ListView.builder(
              itemCount: _generos.length,
              itemBuilder: (context, i) {
                final g = _generos[i];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    title: Text(
                      g.nombreGenero,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      g.descripcionGenero ?? 'Sin descripción',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // BOTÓN EDITAR
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () async {
                            final recargar = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DashFormGeneroScreen(genero: g),
                              ),
                            );
                            if (recargar == true) _cargarGeneros();
                          },
                        ),
                        // BOTÓN BORRAR
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _borrarGenero(g),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      // BOTÓN CREAR
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          final recargar = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DashFormGeneroScreen()),
          );
          if (recargar == true)
            _cargarGeneros(); // Si creamos uno, actualizamos la vista
        },
      ),
    );
  }
}

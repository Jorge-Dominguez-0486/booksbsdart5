import 'package:flutter/material.dart';
import '../../core/supabase_config.dart';
import '../../models/usuario.dart';
import 'dash_form_usuario_screen.dart';

class DashUsuariosScreen extends StatefulWidget {
  const DashUsuariosScreen({super.key});
  @override
  State<DashUsuariosScreen> createState() => _DashUsuariosScreenState();
}

class _DashUsuariosScreenState extends State<DashUsuariosScreen> {
  List<Usuario> _usuarios = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargarUsuarios();
  }

  Future<void> _cargarUsuarios() async {
    setState(() => _loading = true);
    try {
      final res = await supabase
          .from('perfiles')
          .select()
          .order('nombre_completo', ascending: true);
      setState(() {
        _usuarios = (res as List).map((u) => Usuario.fromMap(u)).toList();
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

  Future<void> _borrarUsuario(Usuario usuario) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar Usuario'),
        content: Text(
          '¿Seguro que deseas eliminar a ${usuario.nombreCompleto ?? "este usuario"}?',
        ),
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
    if (confirmar != true) return;

    try {
      await supabase.from('perfiles').delete().eq('id', usuario.id);
      _cargarUsuarios();
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Usuario eliminado')));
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
        title: const Text('Gestión de Usuarios'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          final recargar = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DashFormUsuarioScreen()),
          );
          if (recargar == true) _cargarUsuarios();
        },
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _usuarios.isEmpty
          ? const Center(child: Text('No hay usuarios'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _usuarios.length,
              itemBuilder: (context, i) {
                final u = _usuarios[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: u.isAdmin
                          ? Colors.indigo
                          : Colors.grey.shade300,
                      child: Icon(
                        u.isAdmin ? Icons.admin_panel_settings : Icons.person,
                        color: u.isAdmin ? Colors.white : Colors.grey.shade700,
                      ),
                    ),
                    title: Text(
                      u.nombreCompleto ?? 'Sin nombre',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      u.isAdmin ? '👑 Administrador' : '👤 Cliente',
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
                                builder: (_) =>
                                    DashFormUsuarioScreen(usuario: u),
                              ),
                            );
                            if (recargar == true) _cargarUsuarios();
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _borrarUsuario(u),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

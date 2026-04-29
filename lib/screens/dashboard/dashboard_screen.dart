import 'package:flutter/material.dart';
import '../../core/supabase_config.dart';
import 'dash_libros_screen.dart';
import 'dash_autores_screen.dart';
import 'dash_generos_screen.dart';
import 'dash_pedidos_screen.dart';
import 'dash_usuarios_screen.dart'; // <- Importación agregada

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, int> _stats = {
    'libros': 0,
    'autores': 0,
    'generos': 0,
    'pedidos': 0,
  };
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargarStats();
  }

  Future<void> _cargarStats() async {
    try {
      final libros = await supabase.from('libros').select('id');
      final autores = await supabase.from('autores').select('id');
      final generos = await supabase.from('generos').select('id');
      final pedidos = await supabase.from('pedidos').select('id');

      setState(() {
        _stats = {
          'libros': (libros as List).length,
          'autores': (autores as List).length,
          'generos': (generos as List).length,
          'pedidos': (pedidos as List).length,
        };
      });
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
        title: const Text('Dashboard Admin'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Resumen',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  // Tarjetas de stats
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.6,
                    children: [
                      _StatCard(
                        titulo: 'Libros',
                        valor: _stats['libros']!,
                        icono: Icons.menu_book,
                        color: Colors.deepPurple,
                      ),
                      _StatCard(
                        titulo: 'Autores',
                        valor: _stats['autores']!,
                        icono: Icons.person,
                        color: Colors.teal,
                      ),
                      _StatCard(
                        titulo: 'Géneros',
                        valor: _stats['generos']!,
                        icono: Icons.category,
                        color: Colors.orange,
                      ),
                      _StatCard(
                        titulo: 'Pedidos',
                        valor: _stats['pedidos']!,
                        icono: Icons.receipt_long,
                        color: Colors.green,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  const Text(
                    'Gestión',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  // Opciones de gestión
                  _GestionTile(
                    icono: Icons.menu_book,
                    titulo: 'Gestionar Libros',
                    color: Colors.deepPurple,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DashLibrosScreen(),
                      ),
                    ),
                  ),
                  _GestionTile(
                    icono: Icons.person,
                    titulo: 'Gestionar Autores',
                    color: Colors.teal,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DashAutoresScreen(),
                      ),
                    ),
                  ),
                  _GestionTile(
                    icono: Icons.category,
                    titulo: 'Gestionar Géneros',
                    color: Colors.orange,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DashGenerosScreen(),
                      ),
                    ),
                  ),
                  _GestionTile(
                    icono: Icons.receipt_long,
                    titulo: 'Ver Pedidos',
                    color: Colors.green,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DashPedidosScreen(),
                      ),
                    ),
                  ),
                  // <- NUEVO TILE AGREGADO AQUÍ ->
                  _GestionTile(
                    icono: Icons.people,
                    titulo: 'Gestionar Usuarios',
                    color: Colors.indigo,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DashUsuariosScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String titulo;
  final int valor;
  final IconData icono;
  final Color color;

  const _StatCard({
    required this.titulo,
    required this.valor,
    required this.icono,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icono, color: color),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$valor',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  titulo,
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GestionTile extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final Color color;
  final VoidCallback onTap;

  const _GestionTile({
    required this.icono,
    required this.titulo,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(icono, color: color),
        ),
        title: Text(
          titulo,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

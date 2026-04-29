import 'package:flutter/material.dart';
import '../../core/supabase_config.dart';
import '../auth/login_screen.dart';
import 'pedidos_screen.dart';

class CuentaScreen extends StatefulWidget {
  const CuentaScreen({super.key});
  @override
  State<CuentaScreen> createState() => _CuentaScreenState();
}

class _CuentaScreenState extends State<CuentaScreen> {
  int _totalLibros = 0;
  int _totalPedidos = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    try {
      final usuario = supabase.auth.currentUser;
      if (usuario == null) return;

      final librosRes = await supabase
          .from('biblioteca_usuarios')
          .select('id')
          .eq('usuario_id', usuario.id);

      final pedidosRes = await supabase
          .from('pedidos')
          .select('id')
          .eq('usuario_id', usuario.id);

      setState(() {
        _totalLibros = (librosRes as List).length;
        _totalPedidos = (pedidosRes as List).length;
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

  Future<void> _logout() async {
    await supabase.auth.signOut();
    if (mounted)
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
  }

  @override
  Widget build(BuildContext context) {
    final usuario = supabase.auth.currentUser;
    final nombre =
        usuario?.userMetadata?['nombre_completo'] ??
        usuario?.email ??
        'Usuario';
    final email = usuario?.email ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Mi Cuenta')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Avatar y datos
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: Text(
                      nombre.isNotEmpty ? nombre[0].toUpperCase() : 'U',
                      style: const TextStyle(fontSize: 40, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    nombre,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email,
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  const SizedBox(height: 24),

                  // Tarjetas de estadísticas
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icono: Icons.library_books,
                          valor: '$_totalLibros',
                          label: 'Libros',
                          color: Colors.deepPurple,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icono: Icons.receipt_long,
                          valor: '$_totalPedidos',
                          label: 'Pedidos',
                          color: Colors.teal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Opciones
                  _OpcionTile(
                    icono: Icons.receipt_long,
                    titulo: 'Mis Pedidos',
                    subtitulo: 'Historial de compras y facturas',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PedidosScreen()),
                    ),
                  ),
                  const Divider(height: 1),
                  _OpcionTile(
                    icono: Icons.logout,
                    titulo: 'Cerrar sesión',
                    subtitulo: 'Salir de tu cuenta',
                    color: Colors.red,
                    onTap: _logout,
                  ),
                ],
              ),
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icono;
  final String valor;
  final String label;
  final Color color;

  const _StatCard({
    required this.icono,
    required this.valor,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            Icon(icono, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              valor,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _OpcionTile extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String subtitulo;
  final VoidCallback onTap;
  final Color? color;

  const _OpcionTile({
    required this.icono,
    required this.titulo,
    required this.subtitulo,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icono, color: color),
      title: Text(
        titulo,
        style: TextStyle(color: color, fontWeight: FontWeight.w500),
      ),
      subtitle: Text(subtitulo),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

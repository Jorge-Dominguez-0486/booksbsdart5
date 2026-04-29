import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/supabase_config.dart';
import '../../core/auth_guard.dart';
import '../../providers/carrito_provider.dart';
import '../auth/login_screen.dart';
import '../bookstore/bookstore_screen.dart';
import '../biblioteca/mis_libros_screen.dart';
import '../cuenta/cuenta_screen.dart';
import '../carrito/carrito_screen.dart';
import '../dashboard/dashboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  bool _esAdmin = false;

  final List<Widget> _pages = const [
    BookstoreScreen(),
    MisLibrosScreen(),
    CuentaScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _verificarAdmin();
  }

  Future<void> _verificarAdmin() async {
    final admin = await AuthGuard.esAdmin();
    if (mounted) setState(() => _esAdmin = admin);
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
    final cantidadCarrito = context.watch<CarritoProvider>().cantidad;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booksbs'),
        actions: [
          // Botón dashboard solo para admins
          if (_esAdmin)
            IconButton(
              icon: const Icon(Icons.dashboard),
              tooltip: 'Dashboard',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DashboardScreen()),
              ),
            ),
          // Carrito con badge
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CarritoScreen()),
                ),
              ),
              if (cantidadCarrito > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 9,
                    backgroundColor: Colors.red,
                    child: Text(
                      '$cantidadCarrito',
                      style: const TextStyle(fontSize: 11, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(icon: const Icon(Icons.logout), onPressed: _logout),
        ],
      ),
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.store), label: 'Tienda'),
          NavigationDestination(
            icon: Icon(Icons.library_books),
            label: 'Mis Libros',
          ),
          NavigationDestination(icon: Icon(Icons.person), label: 'Cuenta'),
        ],
      ),
    );
  }
}

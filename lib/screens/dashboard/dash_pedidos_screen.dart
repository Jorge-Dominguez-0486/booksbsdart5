import 'package:flutter/material.dart';
import '../../core/supabase_config.dart';
import '../../models/pedido.dart';
import 'dash_form_pedido_screen.dart';

class DashPedidosScreen extends StatefulWidget {
  const DashPedidosScreen({super.key});

  @override
  State<DashPedidosScreen> createState() => _DashPedidosScreenState();
}

class _DashPedidosScreenState extends State<DashPedidosScreen> {
  List<Pedido> _pedidos = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargarPedidos();
  }

  Future<void> _cargarPedidos() async {
    setState(() => _loading = true);
    try {
      // Ordenamos por fecha descendente (los más nuevos primero)
      final res = await supabase
          .from('pedidos')
          .select()
          .order('fecha_pedido', ascending: false);
      final pedidos = (res as List).map((p) => Pedido.fromMap(p)).toList();
      if (mounted) setState(() => _pedidos = pedidos);
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _borrarPedido(Pedido pedido) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Pedido'),
        content: Text(
          '¿Seguro que deseas eliminar el pedido #${pedido.id}?\n\nAdvertencia: Esto borrará el registro de venta.',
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
      await supabase.from('pedidos').delete().eq('id', pedido.id);
      _cargarPedidos();
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pedido eliminado permanentemente')),
        );
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al eliminar: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Pedidos'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _pedidos.isEmpty
          ? const Center(
              child: Text('No hay pedidos registrados en la tienda.'),
            )
          : ListView.builder(
              itemCount: _pedidos.length,
              itemBuilder: (context, i) {
                final p = _pedidos[i];

                // Asignamos colores dependiendo del estado
                Color colorEstado = Colors.grey;
                if (p.estadoPago == 'completado') colorEstado = Colors.green;
                if (p.estadoPago == 'pendiente') colorEstado = Colors.orange;
                if (p.estadoPago == 'fallido' || p.estadoPago == 'reembolsado')
                  colorEstado = Colors.red;

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: colorEstado.withOpacity(0.2),
                      child: Icon(Icons.receipt_long, color: colorEstado),
                    ),
                    title: Text(
                      'Pedido #${p.id}  -  \$${p.totalPagado.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Estado: ${p.estadoPago.toUpperCase()}\n'
                      'Fecha: ${p.fechaPedido.toLocal().toString().split(' ')[0]}',
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          tooltip: 'Cambiar Estado',
                          onPressed: () async {
                            final recargar = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DashFormPedidoScreen(pedido: p),
                              ),
                            );
                            if (recargar == true) _cargarPedidos();
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          tooltip: 'Borrar',
                          onPressed: () => _borrarPedido(p),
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

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/supabase_config.dart';
import '../../models/pedido.dart';
import 'factura_screen.dart';

class PedidosScreen extends StatefulWidget {
  const PedidosScreen({super.key});
  @override
  State<PedidosScreen> createState() => _PedidosScreenState();
}

class _PedidosScreenState extends State<PedidosScreen> {
  List<PedidoConDetalle> _pedidos = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargarPedidos();
  }

  Future<void> _cargarPedidos() async {
    try {
      final usuario = supabase.auth.currentUser;
      if (usuario == null) return;

      final res = await supabase
          .from('pedidos')
          .select('*, detalle_pedidos(*, libros(titulo, portada))')
          .eq('usuario_id', usuario.id)
          .order('fecha_pedido', ascending: false);

      setState(() {
        _pedidos = (res as List).map((p) {
          final pedido = Pedido.fromMap(p);
          final detalles = (p['detalle_pedidos'] as List)
              .map((d) => DetallePedidoItem.fromMap(d))
              .toList();
          return PedidoConDetalle(pedido: pedido, detalles: detalles);
        }).toList();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis Pedidos')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _pedidos.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 80,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No tienes pedidos aún',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: _pedidos.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final item = _pedidos[i];
                final fecha = DateFormat(
                  'dd/MM/yyyy HH:mm',
                ).format(item.pedido.fechaPedido);
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Encabezado del pedido
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Pedido #${item.pedido.id}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            _EstadoChip(estado: item.pedido.estadoPago),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          fecha,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        const Divider(height: 16),
                        // Lista de libros del pedido
                        ...item.detalles.map(
                          (d) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: d.portada != null
                                      ? Image.network(
                                          d.portada!,
                                          width: 36,
                                          height: 48,
                                          fit: BoxFit.cover,
                                        )
                                      : const Icon(Icons.book, size: 36),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    d.tituloLibro,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  '\$${d.precioCompra.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Divider(height: 16),
                        // Total y botón factura
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total: \$${item.pedido.totalPagado.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      FacturaScreen(pedidoConDetalle: item),
                                ),
                              ),
                              icon: const Icon(Icons.picture_as_pdf, size: 18),
                              label: const Text('Ver factura'),
                            ),
                          ],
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

// Modelos auxiliares para esta pantalla
class DetallePedidoItem {
  final int id;
  final String tituloLibro;
  final String? portada;
  final double precioCompra;

  DetallePedidoItem({
    required this.id,
    required this.tituloLibro,
    this.portada,
    required this.precioCompra,
  });

  factory DetallePedidoItem.fromMap(Map<String, dynamic> map) {
    return DetallePedidoItem(
      id: map['id'],
      tituloLibro: map['libros']?['titulo'] ?? 'Libro eliminado',
      portada: map['libros']?['portada'],
      precioCompra: (map['precio_compra'] as num).toDouble(),
    );
  }
}

class PedidoConDetalle {
  final Pedido pedido;
  final List<DetallePedidoItem> detalles;
  PedidoConDetalle({required this.pedido, required this.detalles});
}

class _EstadoChip extends StatelessWidget {
  final String estado;
  const _EstadoChip({required this.estado});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (estado) {
      case 'completado':
        color = Colors.green;
        break;
      case 'pendiente':
        color = Colors.orange;
        break;
      default:
        color = Colors.red;
    }
    return Chip(
      label: Text(
        estado.toUpperCase(),
        style: const TextStyle(fontSize: 11, color: Colors.white),
      ),
      backgroundColor: color,
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

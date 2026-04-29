import 'package:flutter/material.dart';
import '../../core/supabase_config.dart';
import '../../models/pedido.dart';

class DashFormPedidoScreen extends StatefulWidget {
  final Pedido pedido;

  const DashFormPedidoScreen({super.key, required this.pedido});

  @override
  State<DashFormPedidoScreen> createState() => _DashFormPedidoScreenState();
}

class _DashFormPedidoScreenState extends State<DashFormPedidoScreen> {
  late String _estadoPago;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // Cargamos el estado actual del pedido
    _estadoPago = widget.pedido.estadoPago;
    // Por seguridad, si viene vacío o nulo en la BD, lo forzamos a pendiente
    if (_estadoPago.isEmpty) _estadoPago = 'pendiente';
  }

  Future<void> _guardar() async {
    setState(() => _saving = true);

    try {
      // Actualizamos solo la columna estado_pago en Supabase
      await supabase
          .from('pedidos')
          .update({'estado_pago': _estadoPago})
          .eq('id', widget.pedido.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Estado del pedido actualizado')),
        );
        Navigator.pop(
          context,
          true,
        ); // Regresamos 'true' para recargar la lista
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Editar Pedido #${widget.pedido.id}'),
        backgroundColor: Colors.green, // Código de color para ventas/pedidos
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Tarjeta informativa con los datos que NO se pueden editar
          Card(
            elevation: 0,
            color: Colors.green.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ListTile(
                    title: const Text(
                      'Total del Pedido',
                      style: TextStyle(color: Colors.grey),
                    ),
                    subtitle: Text(
                      '\$${widget.pedido.totalPagado.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    leading: const Icon(
                      Icons.monetization_on,
                      color: Colors.green,
                      size: 40,
                    ),
                    contentPadding: EdgeInsets.zero,
                  ),
                  const Divider(),
                  ListTile(
                    title: const Text('Fecha de Compra'),
                    subtitle: Text(
                      widget.pedido.fechaPedido.toLocal().toString().split(
                        '.',
                      )[0],
                    ),
                    leading: const Icon(
                      Icons.calendar_today,
                      color: Colors.blue,
                    ),
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),

          const Text(
            'Modificar Estado:',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),

          // Dropdown para cambiar el estado
          DropdownButtonFormField<String>(
            value: _estadoPago,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.sync_alt),
            ),
            items: const [
              DropdownMenuItem(value: 'pendiente', child: Text('Pendiente')),
              DropdownMenuItem(value: 'completado', child: Text('Completado')),
              DropdownMenuItem(value: 'fallido', child: Text('Fallido')),
              DropdownMenuItem(
                value: 'reembolsado',
                child: Text('Reembolsado'),
              ),
            ],
            onChanged: (val) => setState(() => _estadoPago = val!),
          ),

          const SizedBox(height: 40),
          ElevatedButton(
            onPressed: _saving ? null : _guardar,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: _saving
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text(
                    'GUARDAR CAMBIOS',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        ],
      ),
    );
  }
}

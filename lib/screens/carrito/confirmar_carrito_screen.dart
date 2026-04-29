import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/supabase_config.dart';
import '../../providers/carrito_provider.dart';
import '../home/home_screen.dart'; // O la ruta principal a donde quieras redirigir después de comprar

class ConfirmarCarritoScreen extends StatefulWidget {
  const ConfirmarCarritoScreen({super.key});

  @override
  State<ConfirmarCarritoScreen> createState() => _ConfirmarCarritoScreenState();
}

class _ConfirmarCarritoScreenState extends State<ConfirmarCarritoScreen> {
  bool _procesando = false;

  Future<void> _procesarPago(CarritoProvider carrito) async {
    if (carrito.items.isEmpty) return;

    setState(() => _procesando = true);

    try {
      final usuario = supabase.auth.currentUser;
      if (usuario == null)
        throw Exception('Debes iniciar sesión para comprar.');

      // 1. Crear el Pedido Principal
      final pedidoData = {
        'usuario_id': usuario.id,
        'total_pagado': carrito.total,
        'estado_pago':
            'completado', // Para este proyecto asumimos que el pago pasa directo
      };

      // Insertamos y pedimos que nos regrese el ID generado
      final resPedido = await supabase
          .from('pedidos')
          .insert(pedidoData)
          .select('id')
          .single();
      final pedidoId = resPedido['id'];

      // 2. Preparar los Detalles del Pedido y la Biblioteca
      final detalles = [];
      final biblioteca = [];

      for (var item in carrito.items.values) {
        detalles.add({
          'pedido_id': pedidoId,
          'libro_id': item.libroId,
          'precio_unitario': item.precio,
        });

        biblioteca.add({'usuario_id': usuario.id, 'libro_id': item.libroId});
      }

      // 3. Insertar Detalles
      await supabase.from('detalles_pedido').insert(detalles);

      // 4. Agregar a la Biblioteca
      // Lo hacemos uno por uno para ignorar el error si el usuario ya tenía un libro de antes
      for (var lib in biblioteca) {
        try {
          await supabase.from('biblioteca_usuarios').insert(lib);
        } catch (e) {
          debugPrint('El libro ya estaba en la biblioteca: $e');
        }
      }

      // 5. Limpiar Carrito Local
      carrito.limpiar();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              '¡Compra exitosa! Los libros están en tu biblioteca.',
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 4),
          ),
        );

        // 6. Redirigir al usuario al Inicio para que vea sus libros nuevos
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
          (route) => false, // Elimina el historial de pantallas hacia atrás
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al procesar el pago: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _procesando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Usamos el provider para obtener los libros que están en el carrito
    final carrito = Provider.of<CarritoProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirmar Compra'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Lista de Resumen
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: carrito.items.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, i) {
                final item = carrito.items.values.toList()[i];
                return ListTile(
                  leading: const Icon(Icons.check_circle, color: Colors.green),
                  title: Text(
                    item.titulo,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  trailing: Text(
                    '\$${item.precio.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 16),
                  ),
                );
              },
            ),
          ),

          // Panel Inferior con el Total y Botón de Pago
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.deepPurple.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                ),
              ],
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(30),
              ),
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total a Pagar:',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        '\$${carrito.total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _procesando || carrito.items.isEmpty
                        ? null
                        : () => _procesarPago(carrito),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: _procesando
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'PROCESAR PAGO',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

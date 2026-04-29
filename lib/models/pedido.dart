class Pedido {
  final int id;
  final DateTime fechaPedido;
  final double totalPagado;
  final String estadoPago;

  Pedido({
    required this.id,
    required this.fechaPedido,
    required this.totalPagado,
    required this.estadoPago,
  });

  factory Pedido.fromMap(Map<String, dynamic> map) {
    return Pedido(
      id: map['id'],
      fechaPedido: DateTime.parse(map['fecha_pedido']),
      totalPagado: (map['total_pagado'] as num).toDouble(),
      estadoPago: map['estado_pago'] ?? 'pendiente',
    );
  }
}
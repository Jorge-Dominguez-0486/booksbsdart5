import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../../core/supabase_config.dart';
import 'pedidos_screen.dart';

class FacturaScreen extends StatelessWidget {
  final PedidoConDetalle pedidoConDetalle;
  const FacturaScreen({super.key, required this.pedidoConDetalle});

  Future<pw.Document> _generarPDF() async {
    final pdf = pw.Document();
    final pedido = pedidoConDetalle.pedido;
    final detalles = pedidoConDetalle.detalles;
    final usuario = supabase.auth.currentUser;
    final nombre =
        usuario?.userMetadata?['nombre_completo'] ??
        usuario?.email ??
        'Cliente';
    final email = usuario?.email ?? '';
    final fecha = DateFormat('dd/MM/yyyy HH:mm').format(pedido.fechaPedido);

    final subtotal = pedido.totalPagado / 1.16;
    final iva = pedido.totalPagado - subtotal;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Encabezado
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'BOOKSBS',
                        style: pw.TextStyle(
                          fontSize: 28,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        'Librería Digital',
                        style: const pw.TextStyle(
                          fontSize: 14,
                          color: PdfColors.grey,
                        ),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'FACTURA',
                        style: pw.TextStyle(
                          fontSize: 20,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.deepPurple,
                        ),
                      ),
                      pw.Text(
                        '# ${pedido.id}',
                        style: const pw.TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ],
              ),
              pw.Divider(thickness: 2, color: PdfColors.deepPurple),
              pw.SizedBox(height: 16),

              // Datos del cliente y fecha
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'CLIENTE',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.grey,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        nombre,
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                      pw.Text(email),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'FECHA',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.grey,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(fecha),
                      pw.Text(
                        'Estado: ${pedido.estadoPago.toUpperCase()}',
                        style: pw.TextStyle(
                          color: PdfColors.green,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 24),

              // Tabla de productos
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300),
                columnWidths: {
                  0: const pw.FlexColumnWidth(4),
                  1: const pw.FlexColumnWidth(2),
                },
                children: [
                  // Encabezado tabla
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(
                      color: PdfColors.deepPurple,
                    ),
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          'Producto',
                          style: pw.TextStyle(
                            color: PdfColors.white,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          'Precio',
                          style: pw.TextStyle(
                            color: PdfColors.white,
                            fontWeight: pw.FontWeight.bold,
                          ),
                          textAlign: pw.TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                  // Filas de productos
                  ...detalles.map(
                    (d) => pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(d.tituloLibro),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            '\$${d.precioCompra.toStringAsFixed(2)}',
                            textAlign: pw.TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 16),

              // Totales
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.SizedBox(
                  width: 200,
                  child: pw.Column(
                    children: [
                      _filaTotalPDF(
                        'Subtotal',
                        '\$${subtotal.toStringAsFixed(2)}',
                      ),
                      _filaTotalPDF('IVA (16%)', '\$${iva.toStringAsFixed(2)}'),
                      pw.Divider(thickness: 1),
                      _filaTotalPDF(
                        'TOTAL',
                        '\$${pedido.totalPagado.toStringAsFixed(2)}',
                        bold: true,
                      ),
                    ],
                  ),
                ),
              ),
              pw.Spacer(),

              // Pie de página
              pw.Divider(),
              pw.Center(
                child: pw.Text(
                  'Gracias por tu compra en Booksbs — booksbs.com',
                  style: const pw.TextStyle(
                    color: PdfColors.grey,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf;
  }

  pw.Widget _filaTotalPDF(String label, String valor, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
              fontSize: bold ? 13 : 11,
            ),
          ),
          pw.Text(
            valor,
            style: pw.TextStyle(
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
              fontSize: bold ? 13 : 11,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Factura #${pedidoConDetalle.pedido.id}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Compartir PDF',
            onPressed: () async {
              final pdf = await _generarPDF();
              await Printing.sharePdf(
                bytes: await pdf.save(),
                filename: 'factura_${pedidoConDetalle.pedido.id}.pdf',
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<pw.Document>(
        future: _generarPDF(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return PdfPreview(
            build: (_) => snapshot.data!.save(),
            allowPrinting: true,
            allowSharing: true,
            canChangeOrientation: false,
            canChangePageFormat: false,
            pdfFileName: 'factura_${pedidoConDetalle.pedido.id}.pdf',
          );
        },
      ),
    );
  }
}

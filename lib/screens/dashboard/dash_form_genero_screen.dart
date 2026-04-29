import 'package:flutter/material.dart';
import '../../core/supabase_config.dart';
import '../../models/genero.dart';

class DashFormGeneroScreen extends StatefulWidget {
  final Genero? genero; // Si es null es Crear. Si tiene datos es Editar.

  const DashFormGeneroScreen({super.key, this.genero});

  @override
  State<DashFormGeneroScreen> createState() => _DashFormGeneroScreenState();
}

class _DashFormGeneroScreenState extends State<DashFormGeneroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _descripcionCtrl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // Si estamos editando, llenamos los campos de texto
    if (widget.genero != null) {
      _nombreCtrl.text = widget.genero!.nombreGenero;
      _descripcionCtrl.text = widget.genero!.descripcionGenero ?? '';
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final data = {
        'nombre_genero': _nombreCtrl.text.trim(),
        'descripcion_genero': _descripcionCtrl.text.trim(),
      };

      if (widget.genero == null) {
        // CREAR NUEVO
        await supabase.from('generos').insert(data);
      } else {
        // ACTUALIZAR EXISTENTE
        await supabase.from('generos').update(data).eq('id', widget.genero!.id);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Género guardado correctamente')),
        );
        // Regresamos "true" a la pantalla anterior para avisar que debe recargar la lista
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al guardar: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final esEdicion = widget.genero != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(esEdicion ? 'Editar Género' : 'Nuevo Género'),
        backgroundColor:
            Colors.orange, // Manteniendo tu código de colores del Dashboard
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nombreCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre del Género',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v!.isEmpty ? 'Requerido' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descripcionCtrl,
              decoration: const InputDecoration(
                labelText: 'Descripción (Opcional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _guardar,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _saving
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'GUARDAR',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

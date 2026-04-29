import 'dart:io' as io;
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/supabase_config.dart';
import '../../models/autor.dart';

class DashFormAutorScreen extends StatefulWidget {
  final Autor? autor;
  const DashFormAutorScreen({super.key, this.autor});

  @override
  State<DashFormAutorScreen> createState() => _DashFormAutorScreenState();
}

class _DashFormAutorScreenState extends State<DashFormAutorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _biografiaCtrl = TextEditingController();

  bool _saving = false;

  Uint8List? _imagenBytes; // Para Web (Chrome)
  String? _imagenRuta; // Para Celulares (Android/iOS)
  String? _imagenNombre;
  String? _imagenUrlActual;

  @override
  void initState() {
    super.initState();
    if (widget.autor != null) {
      _nombreCtrl.text = widget.autor!.nombreAutor;
      _biografiaCtrl.text = widget.autor!.biografia ?? '';
      _imagenUrlActual = widget.autor!.foto;
    }
  }

  Future<void> _seleccionarImagen() async {
    final ImagePicker picker = ImagePicker();
    // Abre la galería nativa dependiendo de si estás en Web o Celular
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() => _imagenNombre = image.name);

      if (kIsWeb) {
        // En Web extraemos los bytes directamente a la memoria
        final bytes = await image.readAsBytes();
        setState(() => _imagenBytes = bytes);
      } else {
        // En Celular guardamos la ruta del archivo físico
        setState(() => _imagenRuta = image.path);
      }
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      String? fotoUrlFinal = _imagenUrlActual;

      // Proceso para subir la foto a Supabase si seleccionaron una nueva
      if ((_imagenBytes != null || _imagenRuta != null) &&
          _imagenNombre != null) {
        final extension = _imagenNombre!.split('.').last;
        final nombreArchivo =
            'autor_${DateTime.now().millisecondsSinceEpoch}.$extension';

        if (kIsWeb) {
          // Subida optimizada para la Web
          await supabase.storage
              .from('autores')
              .uploadBinary(nombreArchivo, _imagenBytes!);
        } else {
          // Subida optimizada para Celulares
          await supabase.storage
              .from('autores')
              .upload(nombreArchivo, io.File(_imagenRuta!));
        }

        fotoUrlFinal = supabase.storage
            .from('autores')
            .getPublicUrl(nombreArchivo);
      }

      final data = {
        'nombre_autor': _nombreCtrl.text.trim(),
        'biografia': _biografiaCtrl.text.trim(),
        'foto': fotoUrlFinal,
      };

      if (widget.autor == null) {
        // Insertar nuevo autor
        await supabase.from('autores').insert(data);
      } else {
        // Actualizar autor existente
        await supabase.from('autores').update(data).eq('id', widget.autor!.id);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Autor guardado correctamente ✅')),
        );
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

  // Define qué tipo de imagen mostrar en el avatar circular
  ImageProvider? _obtenerProveedorImagen() {
    if (_imagenBytes != null) {
      return MemoryImage(_imagenBytes!);
    } else if (_imagenRuta != null) {
      return FileImage(io.File(_imagenRuta!));
    } else if (_imagenUrlActual != null) {
      return NetworkImage(_imagenUrlActual!);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final esEdicion = widget.autor != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(esEdicion ? 'Editar Autor' : 'Nuevo Autor'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: GestureDetector(
                onTap: _seleccionarImagen,
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.teal.shade100,
                  backgroundImage: _obtenerProveedorImagen(),
                  child:
                      (_imagenBytes == null &&
                          _imagenRuta == null &&
                          _imagenUrlActual == null)
                      ? const Icon(
                          Icons.camera_alt,
                          size: 40,
                          color: Colors.teal,
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Center(
              child: Text(
                'Toca para subir una foto',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nombreCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre del Autor',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              validator: (v) => v!.isEmpty ? 'El nombre es requerido' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _biografiaCtrl,
              decoration: const InputDecoration(
                labelText: 'Biografía',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _saving ? null : _guardar,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _saving
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 3,
                      ),
                    )
                  : const Text(
                      'GUARDAR',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

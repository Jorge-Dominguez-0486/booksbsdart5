import 'dart:io' as io;
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/supabase_config.dart';
import '../../models/libro.dart';
import '../../models/autor.dart';
import '../../models/genero.dart';

class DashFormLibroScreen extends StatefulWidget {
  final Libro? libro;

  const DashFormLibroScreen({super.key, this.libro});

  @override
  State<DashFormLibroScreen> createState() => _DashFormLibroScreenState();
}

class _DashFormLibroScreenState extends State<DashFormLibroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloCtrl = TextEditingController();
  final _descripcionCtrl = TextEditingController();
  final _precioCtrl = TextEditingController();
  final _fechaCtrl = TextEditingController();
  final _duracionCtrl = TextEditingController();

  String _estadoPublicacion = 'disponible';
  String _formato = 'ebook';

  bool _saving = false;
  bool _loadingDatos = true;

  // Variables para soportar Web y Celulares
  Uint8List? _imagenBytes; // Para Web (Chrome)
  String? _imagenRuta; // Para Android/iOS
  String? _imagenNombre;
  String? _imagenUrlActual;

  // Listas para los selectores múltiples
  List<Autor> _todosAutores = [];
  List<Genero> _todosGeneros = [];
  List<int> _autoresSeleccionados = [];
  List<int> _generosSeleccionados = [];

  @override
  void initState() {
    super.initState();
    _cargarCatalogos();

    if (widget.libro != null) {
      final l = widget.libro!;
      _tituloCtrl.text = l.titulo;
      _descripcionCtrl.text = l.descripcion ?? '';
      _precioCtrl.text = l.precio.toString();
      _fechaCtrl.text = l.fechaLanzamiento ?? '';
      _duracionCtrl.text = l.duracionMinutos?.toString() ?? '';
      _estadoPublicacion = l.estadoPublicacion;
      _formato = l.formato;
      _imagenUrlActual = l.portada;

      // Llenar los seleccionados actualmente
      _autoresSeleccionados = l.autores.map((a) => a.id).toList();
      _generosSeleccionados = l.generos.map((g) => g.id).toList();
    }
  }

  Future<void> _cargarCatalogos() async {
    try {
      final resAutores = await supabase
          .from('autores')
          .select()
          .order('nombre_autor');
      final resGeneros = await supabase
          .from('generos')
          .select()
          .order('nombre_genero');

      if (mounted) {
        setState(() {
          _todosAutores = (resAutores as List)
              .map((a) => Autor.fromMap(a))
              .toList();
          _todosGeneros = (resGeneros as List)
              .map((g) => Genero.fromMap(g))
              .toList();
          _loadingDatos = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al cargar datos: $e')));
      }
    }
  }

  Future<void> _seleccionarImagen() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() => _imagenNombre = image.name);

      if (kIsWeb) {
        // En Web, extraemos los bytes directamente
        final bytes = await image.readAsBytes();
        setState(() => _imagenBytes = bytes);
      } else {
        // En Celular, tomamos la ruta física
        setState(() => _imagenRuta = image.path);
      }
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_autoresSeleccionados.isEmpty || _generosSeleccionados.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes seleccionar al menos un autor y un género'),
        ),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      String? portadaUrlFinal = _imagenUrlActual;

      // 1. Subir imagen si se seleccionó una nueva
      if ((_imagenBytes != null || _imagenRuta != null) &&
          _imagenNombre != null) {
        final extension = _imagenNombre!.split('.').last;
        final nombreArchivo =
            '${DateTime.now().millisecondsSinceEpoch}.$extension';

        if (kIsWeb) {
          // Subida optimizada para Web
          await supabase.storage
              .from('portadas')
              .uploadBinary(nombreArchivo, _imagenBytes!);
        } else {
          // Subida optimizada para Celulares
          await supabase.storage
              .from('portadas')
              .upload(nombreArchivo, io.File(_imagenRuta!));
        }

        portadaUrlFinal = supabase.storage
            .from('portadas')
            .getPublicUrl(nombreArchivo);
      }

      // 2. Preparar datos del libro
      final dataLibro = {
        'titulo': _tituloCtrl.text.trim(),
        'descripcion': _descripcionCtrl.text.trim(),
        'precio': double.tryParse(_precioCtrl.text) ?? 0.0,
        'estado_publicacion': _estadoPublicacion,
        'formato': _formato,
        'fecha_lanzamiento': _fechaCtrl.text.isEmpty ? null : _fechaCtrl.text,
        'duracion_minutos': _duracionCtrl.text.isEmpty
            ? null
            : int.tryParse(_duracionCtrl.text),
        'portada': portadaUrlFinal,
      };

      int libroId;

      // 3. Insertar o Actualizar el Libro
      if (widget.libro == null) {
        // Insertar y pedir que nos devuelva el ID creado
        final res = await supabase
            .from('libros')
            .insert(dataLibro)
            .select('id')
            .single();
        libroId = res['id'];
      } else {
        libroId = widget.libro!.id;
        await supabase.from('libros').update(dataLibro).eq('id', libroId);
      }

      // 4. Actualizar Relaciones (Borramos las viejas y metemos las nuevas)
      await supabase.from('libro_autores').delete().eq('libro_id', libroId);
      await supabase.from('libro_generos').delete().eq('libro_id', libroId);

      final insertAutores = _autoresSeleccionados
          .map((idAutor) => {'libro_id': libroId, 'autor_id': idAutor})
          .toList();
      final insertGeneros = _generosSeleccionados
          .map((idGenero) => {'libro_id': libroId, 'genero_id': idGenero})
          .toList();

      await supabase.from('libro_autores').insert(insertAutores);
      await supabase.from('libro_generos').insert(insertGeneros);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Libro guardado con éxito')),
        );
        Navigator.pop(context, true);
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

  // Función auxiliar para mostrar la imagen correcta según la plataforma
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
    if (_loadingDatos) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.libro != null ? 'Editar Libro' : 'Nuevo Libro'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // --- PORTADA ---
            Center(
              child: GestureDetector(
                onTap: _seleccionarImagen,
                child: Container(
                  height: 200,
                  width: 140,
                  decoration: BoxDecoration(
                    color: Colors.deepPurple.shade50,
                    borderRadius: BorderRadius.circular(12),
                    image: _obtenerProveedorImagen() != null
                        ? DecorationImage(
                            image: _obtenerProveedorImagen()!,
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child:
                      _imagenBytes == null &&
                          _imagenRuta == null &&
                          _imagenUrlActual == null
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate,
                              size: 50,
                              color: Colors.deepPurple,
                            ),
                            Text('Subir Portada'),
                          ],
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // --- DATOS PRINCIPALES ---
            TextFormField(
              controller: _tituloCtrl,
              decoration: const InputDecoration(
                labelText: 'Título del Libro',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v!.isEmpty ? 'Requerido' : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _precioCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Precio (\$)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.attach_money),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) => v!.isEmpty ? 'Requerido' : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _formato,
                    decoration: const InputDecoration(
                      labelText: 'Formato',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'ebook', child: Text('E-Book')),
                      DropdownMenuItem(
                        value: 'audiobook',
                        child: Text('Audiobook'),
                      ),
                      DropdownMenuItem(value: 'fisico', child: Text('Físico')),
                    ],
                    onChanged: (val) => setState(() => _formato = val!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // --- ESTADO Y FECHA ---
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _estadoPublicacion,
                    decoration: const InputDecoration(
                      labelText: 'Estado',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'disponible',
                        child: Text('Disponible'),
                      ),
                      DropdownMenuItem(
                        value: 'proximamente',
                        child: Text('Próximamente'),
                      ),
                    ],
                    onChanged: (val) =>
                        setState(() => _estadoPublicacion = val!),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _fechaCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Lanzamiento',
                      hintText: 'Ej. 2026-05-10',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Solo mostrar duración si es audiobook
            if (_formato == 'audiobook') ...[
              TextFormField(
                controller: _duracionCtrl,
                decoration: const InputDecoration(
                  labelText: 'Duración (minutos)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
            ],

            TextFormField(
              controller: _descripcionCtrl,
              decoration: const InputDecoration(
                labelText: 'Sinopsis / Descripción',
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 24),

            // --- RELACIONES (AUTORES Y GÉNEROS) ---
            const Text(
              'Autores',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Wrap(
              spacing: 8,
              children: _todosAutores.map((a) {
                final isSelected = _autoresSeleccionados.contains(a.id);
                return FilterChip(
                  label: Text(a.nombreAutor),
                  selected: isSelected,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (bool selected) {
                    setState(() {
                      if (selected) {
                        _autoresSeleccionados.add(a.id);
                      } else {
                        _autoresSeleccionados.remove(a.id);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            const Text(
              'Géneros',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Wrap(
              spacing: 8,
              children: _todosGeneros.map((g) {
                final isSelected = _generosSeleccionados.contains(g.id);
                return FilterChip(
                  label: Text(g.nombreGenero),
                  selected: isSelected,
                  selectedColor: Colors.deepPurple.shade100,
                  onSelected: (bool selected) {
                    setState(() {
                      if (selected) {
                        _generosSeleccionados.add(g.id);
                      } else {
                        _generosSeleccionados.remove(g.id);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            // --- BOTÓN GUARDAR ---
            ElevatedButton(
              onPressed: _saving ? null : _guardar,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _saving
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'GUARDAR LIBRO',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/supabase_config.dart';
import '../../models/libro.dart';
import '../../models/contenido_libro.dart';

class AudioPlayerScreen extends StatefulWidget {
  final Libro libro;
  const AudioPlayerScreen({super.key, required this.libro});
  @override
  State<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen> {
  final AudioPlayer _player = AudioPlayer();
  ContenidoLibro? _pista;
  bool _loading = true;
  bool _cargandoAudio = false;

  @override
  void initState() {
    super.initState();
    _cargarAudio();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _cargarAudio() async {
    try {
      final res = await supabase
          .from('contenido_libros')
          .select()
          .eq('libro_id', widget.libro.id)
          .eq('tipo_contenido', 'audio')
          .order('orden')
          .limit(1)
          .single();

      _pista = ContenidoLibro.fromMap(res);

      setState(() => _cargandoAudio = true);
      await _player.setUrl(_pista!.archivo);
      setState(() => _cargandoAudio = false);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _formatDuration(Duration d) {
    final min = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final sec = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$min:$sec';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.libro.titulo)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _pista == null
              ? const Center(
                  child: Text('Este audiobook no tiene audio aún'))
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Portada grande
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: widget.libro.portada != null
                            ? CachedNetworkImage(
                                imageUrl: widget.libro.portada!,
                                height: 260,
                                width: 260,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                height: 260,
                                width: 260,
                                color: Colors.grey[300],
                                child: const Icon(Icons.headphones,
                                    size: 100)),
                      ),
                      const SizedBox(height: 32),
                      // Título
                      Text(widget.libro.titulo,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      // Autores
                      if (widget.libro.autores.isNotEmpty)
                        Text(
                          widget.libro.autores
                              .map((a) => a.nombreAutor)
                              .join(', '),
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 14),
                        ),
                      const SizedBox(height: 32),
                      // Barra de progreso
                      if (_cargandoAudio)
                        const CircularProgressIndicator()
                      else
                        StreamBuilder<Duration>(
                          stream: _player.positionStream,
                          builder: (context, snapshot) {
                            final posicion =
                                snapshot.data ?? Duration.zero;
                            final duracion =
                                _player.duration ?? Duration.zero;
                            return Column(
                              children: [
                                Slider(
                                  value: posicion.inSeconds
                                      .toDouble()
                                      .clamp(0,
                                          duracion.inSeconds.toDouble()),
                                  max: duracion.inSeconds
                                      .toDouble()
                                      .clamp(1, double.infinity),
                                  onChanged: (v) => _player.seek(
                                      Duration(seconds: v.round())),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(_formatDuration(posicion),
                                          style: const TextStyle(
                                              fontSize: 12)),
                                      Text(_formatDuration(duracion),
                                          style: const TextStyle(
                                              fontSize: 12)),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      const SizedBox(height: 16),
                      // Controles
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Retroceder 10s
                          IconButton(
                            iconSize: 40,
                            icon: const Icon(Icons.replay_10),
                            onPressed: () {
                              final pos = _player.position;
                              _player.seek(pos -
                                  const Duration(seconds: 10));
                            },
                          ),
                          const SizedBox(width: 16),
                          // Play/Pause
                          StreamBuilder<bool>(
                            stream: _player.playingStream,
                            builder: (context, snapshot) {
                              final playing = snapshot.data ?? false;
                              return CircleAvatar(
                                radius: 32,
                                backgroundColor: Theme.of(context)
                                    .colorScheme
                                    .primary,
                                child: IconButton(
                                  iconSize: 36,
                                  color: Colors.white,
                                  icon: Icon(playing
                                      ? Icons.pause
                                      : Icons.play_arrow),
                                  onPressed: () => playing
                                      ? _player.pause()
                                      : _player.play(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 16),
                          // Adelantar 10s
                          IconButton(
                            iconSize: 40,
                            icon: const Icon(Icons.forward_10),
                            onPressed: () {
                              final pos = _player.position;
                              _player.seek(pos +
                                  const Duration(seconds: 10));
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
    );
  }
}
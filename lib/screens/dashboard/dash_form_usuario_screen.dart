import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/supabase_config.dart';
import '../../models/usuario.dart';

class DashFormUsuarioScreen extends StatefulWidget {
  final Usuario? usuario;
  const DashFormUsuarioScreen({super.key, this.usuario});
  @override
  State<DashFormUsuarioScreen> createState() => _DashFormUsuarioScreenState();
}

class _DashFormUsuarioScreenState extends State<DashFormUsuarioScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _isAdmin = false;
  bool _saving = false;
  bool _verPass = false;

  bool get _esEdicion => widget.usuario != null;

  @override
  void initState() {
    super.initState();
    if (_esEdicion) {
      _nombreCtrl.text = widget.usuario!.nombreCompleto ?? '';
      _isAdmin = widget.usuario!.isAdmin;
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      if (_esEdicion) {
        // Solo editar nombre e is_admin del perfil existente
        await supabase
            .from('perfiles')
            .update({
              'nombre_completo': _nombreCtrl.text.trim(),
              'is_admin': _isAdmin,
            })
            .eq('id', widget.usuario!.id);

        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Usuario actualizado ✅')),
          );
      } else {
        // Crear usuario nuevo en Supabase Auth
        final res = await supabaseAdmin.auth.admin.createUser(
          AdminUserAttributes(
            email: _emailCtrl.text.trim(),
            password: _passCtrl.text.trim(),
            userMetadata: {'nombre_completo': _nombreCtrl.text.trim()},
            emailConfirm: true,
          ),
        );

        // Crear o actualizar su perfil
        if (res.user != null) {
          await supabase.from('perfiles').upsert({
            'id': res.user!.id,
            'nombre_completo': _nombreCtrl.text.trim(),
            'is_admin': _isAdmin,
          });
        }

        if (mounted)
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Usuario creado ✅')));
      }

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar Usuario' : 'Nuevo Usuario'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Avatar
            Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: _isAdmin
                    ? Colors.indigo
                    : Colors.grey.shade300,
                child: Icon(
                  _isAdmin ? Icons.admin_panel_settings : Icons.person,
                  size: 40,
                  color: _isAdmin ? Colors.white : Colors.grey.shade700,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Nombre
            TextFormField(
              controller: _nombreCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre Completo',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              validator: (v) => v!.isEmpty ? 'El nombre es requerido' : null,
            ),
            const SizedBox(height: 16),

            // Email (solo al crear)
            if (!_esEdicion) ...[
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                validator: (v) {
                  if (v!.isEmpty) return 'El correo es requerido';
                  if (!v.contains('@')) return 'Correo inválido';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Contraseña (solo al crear)
              TextFormField(
                controller: _passCtrl,
                obscureText: !_verPass,
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _verPass ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () => setState(() => _verPass = !_verPass),
                  ),
                ),
                validator: (v) {
                  if (v!.isEmpty) return 'La contraseña es requerida';
                  if (v.length < 6) return 'Mínimo 6 caracteres';
                  return null;
                },
              ),
              const SizedBox(height: 16),
            ],

            // Switch Admin
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(8),
              ),
              child: SwitchListTile(
                title: const Text(
                  'Es Administrador',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text('Tendrá acceso al Dashboard'),
                value: _isAdmin,
                activeColor: Colors.indigo,
                onChanged: (val) => setState(() => _isAdmin = val),
              ),
            ),
            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: _saving ? null : _guardar,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _saving
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                      _esEdicion ? 'GUARDAR CAMBIOS' : 'CREAR USUARIO',
                      style: const TextStyle(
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
